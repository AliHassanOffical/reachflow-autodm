require('dotenv').config();
const express = require('express');
const cors = require('cors');
const multer = require('multer');
const axios = require('axios');
const FormData = require('form-data');
const fs = require('fs');
const path = require('path');

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 4000;
const BOT_TOKEN = process.env.TELEGRAM_BOT_TOKEN;
const CHANNEL_ID = process.env.TELEGRAM_CHANNEL_ID;
const META_APP_ID = process.env.META_APP_ID;
const META_APP_SECRET = process.env.META_APP_SECRET;
const META_REDIRECT_URI = process.env.META_REDIRECT_URI || `http://localhost:${PORT}/auth/meta/callback`;
const META_WEBHOOK_VERIFY_TOKEN = process.env.META_WEBHOOK_VERIFY_TOKEN || 'reachflow_verify_2026';
const META_GRAPH = 'https://graph.facebook.com/v21.0';
const DB_FILE = path.join(__dirname, 'data.json');

// Temporary upload folder before forwarding to Telegram Cloud
const upload = multer({ dest: path.join(__dirname, 'tmp_uploads/') });

// Initialize local JSON store (zero-cost, zero-config; can be swapped for Supabase)
function readDB() {
  if (!fs.existsSync(DB_FILE)) {
    const initial = { reels: [], comments: [], dms: [], accounts: [], repliedCommentIds: [] };
    fs.writeFileSync(DB_FILE, JSON.stringify(initial, null, 2));
    return initial;
  }
  const parsed = JSON.parse(fs.readFileSync(DB_FILE, 'utf-8'));
  if (!parsed.accounts) parsed.accounts = [];
  if (!parsed.repliedCommentIds) parsed.repliedCommentIds = [];
  return parsed;
}

function writeDB(data) {
  fs.writeFileSync(DB_FILE, JSON.stringify(data, null, 2));
}

function tgApi(method) {
  return `https://api.telegram.org/bot${BOT_TOKEN}/${method}`;
}

// Public Legal & Policy pages required by Meta App Review / Live Mode
app.get('/privacy-policy', (req, res) => {
  res.sendFile(path.join(__dirname, '..', 'docs', 'privacy-policy.html'));
});
app.get('/data-deletion', (req, res) => {
  res.sendFile(path.join(__dirname, '..', 'docs', 'data-deletion.html'));
});
app.get('/terms', (req, res) => {
  res.sendFile(path.join(__dirname, '..', 'docs', 'terms.html'));
});

// Health check
app.get('/health', (req, res) => {
  res.json({
    ok: true,
    telegramConfigured: Boolean(BOT_TOKEN && CHANNEL_ID && !BOT_TOKEN.includes('your_bot_token')),
  });
});

// Live Telegram Bot & Cloud Channel Status Check
app.get('/api/bot-status', async (req, res) => {
  const start = Date.now();
  const configured = Boolean(BOT_TOKEN && CHANNEL_ID && !BOT_TOKEN.includes('your_bot_token'));
  if (!configured) {
    return res.json({
      live: false,
      backendOnline: true,
      telegramConfigured: false,
      botName: null,
      botUsername: null,
      channelTitle: null,
      latencyMs: Date.now() - start,
      error: 'Telegram Bot Token or Channel ID not configured in .env',
      checkedAt: new Date().toISOString(),
    });
  }
  try {
    const [meRes, chatRes] = await Promise.all([
      axios.get(tgApi('getMe'), { timeout: 6000 }),
      axios.get(tgApi('getChat'), { params: { chat_id: CHANNEL_ID }, timeout: 6000 }),
    ]);
    res.json({
      live: Boolean(meRes.data?.ok && chatRes.data?.ok),
      backendOnline: true,
      telegramConfigured: true,
      botName: meRes.data?.result?.first_name || 'Bot',
      botUsername: meRes.data?.result?.username ? `@${meRes.data.result.username}` : null,
      channelTitle: chatRes.data?.result?.title || CHANNEL_ID,
      latencyMs: Date.now() - start,
      checkedAt: new Date().toISOString(),
    });
  } catch (err) {
    res.json({
      live: false,
      backendOnline: true,
      telegramConfigured: true,
      botName: null,
      botUsername: null,
      channelTitle: null,
      latencyMs: Date.now() - start,
      error: err.response?.data?.description || err.message,
      checkedAt: new Date().toISOString(),
    });
  }
});

// Helper: Get temporary downloadable URL from Telegram Cloud (needed for IG Reels API)
async function getTelegramFileUrl(fileId) {
  if (!fileId || !BOT_TOKEN) return null;
  const fileRes = await axios.get(tgApi('getFile'), { params: { file_id: fileId } });
  const filePath = fileRes.data?.result?.file_path;
  if (!filePath) return null;
  return `https://api.telegram.org/file/bot${BOT_TOKEN}/${filePath}`;
}

// Helper: Publish a Reel to Instagram Graph API (using Telegram Cloud video_url)
async function publishToInstagram(igAccount, videoUrl, caption) {
  const createRes = await axios.post(
    `${META_GRAPH}/${igAccount.igUserId}/media`,
    null,
    {
      params: {
        media_type: 'REELS',
        video_url: videoUrl,
        caption,
        share_to_feed: true,
        access_token: igAccount.accessToken,
      },
    }
  );
  const creationId = createRes.data.id;

  // Poll container status until FINISHED (max ~75s)
  let status = 'IN_PROGRESS';
  for (let i = 0; i < 15; i++) {
    await new Promise((r) => setTimeout(r, 5000));
    const stRes = await axios.get(`${META_GRAPH}/${creationId}`, {
      params: { fields: 'status_code', access_token: igAccount.accessToken },
    });
    status = stRes.data?.status_code || 'IN_PROGRESS';
    if (status === 'FINISHED') break;
    if (status === 'ERROR' || status === 'EXPIRED') {
      throw new Error(`Instagram media processing failed: ${status}`);
    }
  }
  if (status !== 'FINISHED') {
    throw new Error(`Instagram media processing timed out (status: ${status})`);
  }

  const pubRes = await axios.post(
    `${META_GRAPH}/${igAccount.igUserId}/media_publish`,
    null,
    {
      params: {
        creation_id: creationId,
        access_token: igAccount.accessToken,
      },
    }
  );
  return pubRes.data.id; // igMediaId
}

// Helper: Publish a Video/Reel directly to Facebook Page
async function publishToFacebook(fbAccount, filePath, originalName, title, description) {
  const form = new FormData();
  form.append('source', fs.createReadStream(filePath), {
    filename: originalName || 'reel.mp4',
  });
  form.append('title', title);
  form.append('description', description);
  form.append('access_token', fbAccount.accessToken);

  const fbRes = await axios.post(
    `https://graph-video.facebook.com/v21.0/${fbAccount.pageId}/videos`,
    form,
    {
      headers: form.getHeaders(),
      maxContentLength: Infinity,
      maxBodyLength: Infinity,
    }
  );
  return fbRes.data.id; // fbVideoId
}

// 1. Upload Reel -> Telegram Cloud + Real Instagram Reels + Real Facebook Page Video
app.post('/api/reels', upload.single('video'), async (req, res) => {
  try {
    const {
      title,
      bio = '',
      repoLink,
      triggerKeyword = 'link',
      schedule = 'Post Now',
      platforms = 'Telegram',
      author = 'creator',
    } = req.body;
    if (!req.file) {
      return res.status(400).json({ error: 'Video file is required' });
    }
    if (!repoLink) {
      fs.unlinkSync(req.file.path);
      return res.status(400).json({ error: 'repoLink is required' });
    }

    const platformList = platforms.split(',').map((p) => p.trim()).filter(Boolean);
    const lowerPlatforms = platformList.map((p) => p.toLowerCase());
    const db = readDB();
    const publishResults = {};

    let telegramFileId = null;
    let telegramMessageId = null;
    let telegramVideoUrl = null;
    let igMediaId = null;
    let fbVideoId = null;

    // Step A: Upload to Telegram Cloud first (acts as free storage + public video_url for IG)
    if (BOT_TOKEN && CHANNEL_ID && !BOT_TOKEN.includes('your_bot_token')) {
      try {
        const form = new FormData();
        form.append('chat_id', CHANNEL_ID);
        form.append('video', fs.createReadStream(req.file.path), {
          filename: req.file.originalname || 'reel.mp4',
        });
        form.append(
          'caption',
          `🎬 ${title || 'New Reel'}\n${bio ? `📝 ${bio}\n` : ''}🔗 Auto-DM Link: ${repoLink}\n🔑 Keyword: ${triggerKeyword}\n🕒 Schedule: ${schedule}\n📱 Platforms: ${platforms}`
        );

        const tgRes = await axios.post(tgApi('sendVideo'), form, {
          headers: form.getHeaders(),
          maxContentLength: Infinity,
          maxBodyLength: Infinity,
        });

        telegramFileId = tgRes.data?.result?.video?.file_id || null;
        telegramMessageId = tgRes.data?.result?.message_id || null;
        if (telegramFileId) {
          telegramVideoUrl = await getTelegramFileUrl(telegramFileId);
        }
        publishResults.telegram = { ok: true, messageId: telegramMessageId };
      } catch (err) {
        publishResults.telegram = { ok: false, error: err.response?.data?.description || err.message };
      }
    }

    const socialCaption = `${title || 'New Reel'}${bio ? `\n\n${bio}` : ''}\n\nComment "${triggerKeyword}" to get the link in your DM!`;

    // Step B: If Post Now & Facebook selected -> Publish directly to Facebook Page
    if (schedule === 'Post Now' && lowerPlatforms.some((p) => p.includes('facebook'))) {
      const fbAccount = db.accounts.find((a) => a.platform === 'facebook');
      if (fbAccount) {
        try {
          fbVideoId = await publishToFacebook(
            fbAccount,
            req.file.path,
            req.file.originalname,
            title || 'New Reel',
            socialCaption
          );
          publishResults.facebook = { ok: true, videoId: fbVideoId };
        } catch (err) {
          const msg = err.response?.data?.error?.message || err.message;
          console.error('Facebook publish error:', msg);
          publishResults.facebook = { ok: false, error: msg };
        }
      } else {
        publishResults.facebook = { ok: false, error: 'Facebook Page not connected' };
      }
    }

    // Clean up local temp file after Telegram & Facebook uploads finish
    if (fs.existsSync(req.file.path)) {
      fs.unlinkSync(req.file.path);
    }

    // Step C: If Post Now & Instagram selected -> Publish Reel via IG Graph API
    if (schedule === 'Post Now' && lowerPlatforms.some((p) => p.includes('instagram'))) {
      const igAccount = db.accounts.find((a) => a.platform === 'instagram');
      if (igAccount && telegramVideoUrl) {
        try {
          igMediaId = await publishToInstagram(igAccount, telegramVideoUrl, socialCaption);
          publishResults.instagram = { ok: true, mediaId: igMediaId };
        } catch (err) {
          const msg = err.response?.data?.error?.message || err.message;
          console.error('Instagram publish error:', msg);
          publishResults.instagram = { ok: false, error: msg };
        }
      } else if (!igAccount) {
        publishResults.instagram = { ok: false, error: 'Instagram account not connected' };
      } else {
        publishResults.instagram = { ok: false, error: 'Missing Telegram video URL required for Instagram Reels API' };
      }
    }

    const newReel = {
      id: Date.now().toString(),
      title: title || 'Untitled Reel',
      bio,
      repoLink,
      triggerKeyword: triggerKeyword.toLowerCase().trim(),
      schedule,
      platforms: platformList,
      author,
      telegramFileId,
      telegramMessageId,
      igMediaId,
      fbVideoId,
      publishResults,
      createdAt: new Date().toISOString(),
    };

    db.reels.unshift(newReel);
    writeDB(db);

    res.status(201).json({ reel: newReel, publishResults });
  } catch (err) {
    if (req.file && fs.existsSync(req.file.path)) {
      fs.unlinkSync(req.file.path);
    }
    console.error('Upload error:', err.response?.data || err.message);
    res.status(500).json({ error: 'Failed to upload reel', details: err.response?.data || err.message });
  }
});

// 2. List all Reels
app.get('/api/reels', (req, res) => {
  const db = readDB();
  res.json({ reels: db.reels });
});

// 3. Stream/Get Reel video URL from Telegram Cloud
app.get('/api/reels/:id/video-url', async (req, res) => {
  try {
    const db = readDB();
    const reel = db.reels.find((r) => r.id === req.params.id);
    if (!reel) return res.status(404).json({ error: 'Reel not found' });
    if (!reel.telegramFileId || !BOT_TOKEN) {
      return res.status(404).json({ error: 'Telegram file not available' });
    }

    const fileRes = await axios.get(tgApi('getFile'), {
      params: { file_id: reel.telegramFileId },
    });
    const filePath = fileRes.data?.result?.file_path;
    if (!filePath) return res.status(404).json({ error: 'File path not found on Telegram' });

    const url = `https://api.telegram.org/file/bot${BOT_TOKEN}/${filePath}`;
    res.json({ url });
  } catch (err) {
    res.status(500).json({ error: 'Failed to get video URL', details: err.message });
  }
});

// 4. Comment on a Reel -> Auto-DM if comment matches triggerKeyword
app.post('/api/reels/:id/comments', async (req, res) => {
  const { user = 'viewer', text } = req.body;
  if (!text) return res.status(400).json({ error: 'Comment text is required' });

  const db = readDB();
  const reel = db.reels.find((r) => r.id === req.params.id);
  if (!reel) return res.status(404).json({ error: 'Reel not found' });

  const comment = {
    id: Date.now().toString(),
    reelId: reel.id,
    user,
    text,
    createdAt: new Date().toISOString(),
  };
  db.comments.push(comment);

  let autoDmSent = null;
  if (text.toLowerCase().includes(reel.triggerKeyword)) {
    autoDmSent = {
      id: (Date.now() + 1).toString(),
      toUser: user,
      from: 'AutoDM Bot',
      reelId: reel.id,
      message: `Hey ${user}! Here is the repository link you asked for on "${reel.title}": ${reel.repoLink}`,
      createdAt: new Date().toISOString(),
    };
    db.dms.unshift(autoDmSent);
  }

  writeDB(db);
  res.status(201).json({ comment, autoDmSent });
});

app.get('/api/reels/:id/comments', (req, res) => {
  const db = readDB();
  const comments = db.comments.filter((c) => c.reelId === req.params.id);
  res.json({ comments });
});

// 5. Direct Message (DM) -> Routed through Bot first for auto-reply
app.post('/api/dm', async (req, res) => {
  const { fromUser = 'viewer', message, reelId } = req.body;
  if (!message) return res.status(400).json({ error: 'Message is required' });

  const db = readDB();
  const userDm = {
    id: Date.now().toString(),
    from: fromUser,
    toUser: 'AutoDM Bot',
    message,
    createdAt: new Date().toISOString(),
  };
  db.dms.unshift(userDm);

  // Bot checks if message matches any reel's triggerKeyword or asks for repo/link
  let botReply = null;
  const lowerMsg = message.toLowerCase();
  const matchedReel =
    (reelId && db.reels.find((r) => r.id === reelId)) ||
    db.reels.find((r) => lowerMsg.includes(r.triggerKeyword) || lowerMsg.includes('repo') || lowerMsg.includes('link'));

  if (matchedReel) {
    botReply = {
      id: (Date.now() + 1).toString(),
      from: 'AutoDM Bot',
      toUser: fromUser,
      reelId: matchedReel.id,
      message: `🤖 Auto-Reply: Here is the repo for "${matchedReel.title}": ${matchedReel.repoLink}`,
      createdAt: new Date().toISOString(),
    };
    db.dms.unshift(botReply);
  } else {
    botReply = {
      id: (Date.now() + 1).toString(),
      from: 'AutoDM Bot',
      toUser: fromUser,
      message: `🤖 Thanks for your message! Send "link" or "repo" to get the latest repository automatically.`,
      createdAt: new Date().toISOString(),
    };
    db.dms.unshift(botReply);
  }

  writeDB(db);
  res.status(201).json({ userDm, botReply });
});

app.get('/api/dm', (req, res) => {
  const db = readDB();
  res.json({ dms: db.dms });
});

// 6. Meta OAuth 2.0 (One Master App for ALL users — Instagram + Facebook)
app.get('/auth/meta/login', (req, res) => {
  if (!META_APP_ID || !META_APP_SECRET) {
    return res.status(500).send('META_APP_ID or META_APP_SECRET missing in backend/.env');
  }
  const scopes = [
    'public_profile',
    'business_management',
    'pages_show_list',
    'pages_manage_posts',
    'instagram_basic',
    'instagram_content_publish',
    'instagram_manage_comments',
    'instagram_manage_messages',
  ].join(',');
  const state = encodeURIComponent(req.query.userId || 'default_user');
  const authUrl =
    `https://www.facebook.com/v21.0/dialog/oauth` +
    `?client_id=${encodeURIComponent(META_APP_ID)}` +
    `&redirect_uri=${encodeURIComponent(META_REDIRECT_URI)}` +
    `&scope=${encodeURIComponent(scopes)}` +
    `&response_type=code` +
    `&auth_type=rerequest` +
    `&state=${state}`;
  res.redirect(authUrl);
});

// Direct Meta Token Connect (bypasses Meta's localhost business/cancel bug during dev!)
app.post('/api/accounts/meta-token', async (req, res) => {
  const { userToken: rawToken, userId = 'default_user' } = req.body;
  if (!rawToken) return res.status(400).json({ error: 'userToken is required' });
  try {
    // Upgrade short-lived token -> 60-day long-lived token (falls back to rawToken if already long-lived)
    let userToken = rawToken.trim();
    let expiresIn = 5184000;
    try {
      const longRes = await axios.get(`${META_GRAPH}/oauth/access_token`, {
        params: {
          grant_type: 'fb_exchange_token',
          client_id: META_APP_ID,
          client_secret: META_APP_SECRET,
          fb_exchange_token: userToken,
        },
      });
      if (longRes.data?.access_token) {
        userToken = longRes.data.access_token;
        expiresIn = longRes.data.expires_in || 5184000;
      }
    } catch (_) {}

    const pagesRes = await axios.get(`${META_GRAPH}/me/accounts`, {
      params: {
        fields: 'id,name,access_token,instagram_business_account{id,username,profile_picture_url}',
        access_token: userToken,
      },
    });
    const pages = pagesRes.data?.data || [];
    const db = readDB();
    db.accounts = db.accounts.filter(
      (a) => !(a.userId === userId && (a.platform === 'facebook' || a.platform === 'instagram'))
    );

    const saved = [];
    for (const p of pages) {
      db.accounts.push({
        userId,
        platform: 'facebook',
        handle: p.name,
        pageId: p.id,
        accessToken: p.access_token,
        expiresAt: new Date(Date.now() + expiresIn * 1000).toISOString(),
        connectedAt: new Date().toISOString(),
      });
      saved.push({ platform: 'facebook', handle: p.name, pageId: p.id });

      if (p.instagram_business_account) {
        const ig = p.instagram_business_account;
        db.accounts.push({
          userId,
          platform: 'instagram',
          handle: `@${ig.username}`,
          igUserId: ig.id,
          pageId: p.id,
          accessToken: p.access_token,
          expiresAt: new Date(Date.now() + expiresIn * 1000).toISOString(),
          connectedAt: new Date().toISOString(),
        });
        saved.push({ platform: 'instagram', handle: `@${ig.username}`, igUserId: ig.id });
      }
    }

    writeDB(db);
    res.json({ ok: true, connected: saved, pageCount: pages.length });
  } catch (err) {
    console.error('Meta token connect error:', err.response?.data || err.message);
    res.status(500).json({ error: err.response?.data?.error?.message || err.message });
  }
});

app.get('/auth/meta/callback', async (req, res) => {
  const { code, error, error_description, state } = req.query;
  if (error) {
    return res.status(400).send(`<h2>Meta Login Cancelled</h2><p>${error_description || error}</p>`);
  }
  if (!code) {
    return res.status(400).send('Missing authorization code from Meta.');
  }
  try {
    // Step A: Exchange code -> short-lived user token
    const shortRes = await axios.get(`${META_GRAPH}/oauth/access_token`, {
      params: {
        client_id: META_APP_ID,
        client_secret: META_APP_SECRET,
        redirect_uri: META_REDIRECT_URI,
        code,
      },
    });
    const shortToken = shortRes.data.access_token;

    // Step B: Upgrade -> 60-day long-lived user token
    const longRes = await axios.get(`${META_GRAPH}/oauth/access_token`, {
      params: {
        grant_type: 'fb_exchange_token',
        client_id: META_APP_ID,
        client_secret: META_APP_SECRET,
        fb_exchange_token: shortToken,
      },
    });
    const userToken = longRes.data.access_token;
    const expiresIn = longRes.data.expires_in || 5184000;

    // Step C: Fetch connected Facebook Pages & linked Instagram Business/Creator accounts
    const pagesRes = await axios.get(`${META_GRAPH}/me/accounts`, {
      params: {
        fields: 'id,name,access_token,instagram_business_account{id,username,profile_picture_url}',
        access_token: userToken,
      },
    });
    const pages = pagesRes.data?.data || [];
    const userId = decodeURIComponent(state || 'default_user');
    const db = readDB();

    // Remove previous Meta accounts for this user before saving updated ones
    db.accounts = db.accounts.filter(
      (a) => !(a.userId === userId && (a.platform === 'facebook' || a.platform === 'instagram'))
    );

    const saved = [];
    for (const p of pages) {
      const fbAcc = {
        userId,
        platform: 'facebook',
        handle: p.name,
        pageId: p.id,
        accessToken: p.access_token,
        expiresAt: new Date(Date.now() + expiresIn * 1000).toISOString(),
        connectedAt: new Date().toISOString(),
      };
      db.accounts.push(fbAcc);
      saved.push(`Facebook: ${p.name}`);

      if (p.instagram_business_account) {
        const ig = p.instagram_business_account;
        const igAcc = {
          userId,
          platform: 'instagram',
          handle: `@${ig.username}`,
          igUserId: ig.id,
          pageId: p.id,
          accessToken: p.access_token,
          expiresAt: new Date(Date.now() + expiresIn * 1000).toISOString(),
          connectedAt: new Date().toISOString(),
        };
        db.accounts.push(igAcc);
        saved.push(`Instagram: @${ig.username}`);
      }
    }

    writeDB(db);
    res.send(`
      <html>
        <head><meta charset="utf-8"><title>ReachFlow Connected</title></head>
        <body style="font-family:sans-serif;text-align:center;padding:48px;background:#FAFAFC;color:#181826;">
          <h2 style="color:#047857;">✅ Account Connected Successfully!</h2>
          <p>${saved.length ? saved.join(' • ') : 'Meta login succeeded, no linked Facebook Pages/IG Business accounts found yet.'}</p>
          <a href="http://localhost:8088" style="display:inline-block;margin-top:20px;padding:12px 24px;background:#5551FF;color:#fff;text-decoration:none;border-radius:999px;font-weight:600;">Back to ReachFlow</a>
        </body>
      </html>
    `);
  } catch (err) {
    console.error('Meta OAuth callback error:', err.response?.data || err.message);
    res.status(500).send(`<h2>OAuth Failed</h2><pre>${JSON.stringify(err.response?.data || err.message, null, 2)}</pre>`);
  }
});

// Connected Accounts API (safe — hides access tokens)
app.get('/api/accounts', (req, res) => {
  const db = readDB();
  const safe = db.accounts.map(({ accessToken, ...rest }) => rest);
  res.json({
    metaConfigured: Boolean(META_APP_ID && META_APP_SECRET),
    metaLoginUrl: `http://localhost:${PORT}/auth/meta/login`,
    accounts: safe,
  });
});

app.delete('/api/accounts/:platform', (req, res) => {
  const db = readDB();
  db.accounts = db.accounts.filter((a) => a.platform !== req.params.platform);
  writeDB(db);
  res.json({ ok: true });
});

// 7. Meta Webhook (Instagram Comment -> Auto-DM)
app.get('/webhook/meta', (req, res) => {
  const mode = req.query['hub.mode'];
  const token = req.query['hub.verify_token'];
  const challenge = req.query['hub.challenge'];
  if (mode === 'subscribe' && token === META_WEBHOOK_VERIFY_TOKEN) {
    return res.status(200).send(challenge);
  }
  return res.sendStatus(403);
});

app.post('/webhook/meta', async (req, res) => {
  res.sendStatus(200);
  try {
    const entries = req.body?.entry || [];
    const db = readDB();
    for (const entry of entries) {
      for (const change of entry.changes || []) {
        if (change.field === 'comments' && change.value?.text && change.value?.id) {
          const text = change.value.text.toLowerCase();
          const commentId = change.value.id;
          const matchedReel = db.reels.find((r) => text.includes(r.triggerKeyword));
          const igAccount = db.accounts.find((a) => a.platform === 'instagram');

          if (matchedReel && igAccount) {
            await axios.post(
              `${META_GRAPH}/${igAccount.igUserId}/messages`,
              {
                recipient: { comment_id: commentId },
                message: {
                  text: `Hey! Here is the link you asked for on "${matchedReel.title}": ${matchedReel.repoLink}`,
                },
              },
              { params: { access_token: igAccount.accessToken } }
            );
            db.dms.unshift({
              id: Date.now().toString(),
              from: 'AutoDM Bot',
              toUser: change.value?.from?.username || 'ig_user',
              reelId: matchedReel.id,
              message: `Sent Instagram Auto-DM for "${matchedReel.title}"`,
              createdAt: new Date().toISOString(),
            });
            writeDB(db);
          }
        }
      }
    }
  } catch (err) {
    console.error('Meta webhook error:', err.response?.data || err.message);
  }
});

// Helper: Check Instagram comments on live reels & send Private Reply Auto-DM (works on localhost — no tunnel needed!)
async function checkInstagramComments() {
  const db = readDB();
  const igAccount = db.accounts.find((a) => a.platform === 'instagram');
  if (!igAccount || !db.reels.length) return { checked: 0, sent: 0 };

  let checked = 0;
  let sent = 0;
  let dirty = false;

  // Check reels that have an igMediaId, or scan latest IG media if needed
  const reelsWithIg = db.reels.filter((r) => r.igMediaId);
  for (const reel of reelsWithIg) {
    try {
      const commentsRes = await axios.get(`${META_GRAPH}/${reel.igMediaId}/comments`, {
        params: { fields: 'id,text,username,timestamp', access_token: igAccount.accessToken },
      });
      const comments = commentsRes.data?.data || [];
      checked += comments.length;

      for (const c of comments) {
        if (db.repliedCommentIds.includes(c.id)) continue;
        const text = (c.text || '').toLowerCase();
        if (!text.includes(reel.triggerKeyword)) continue;

        try {
          await axios.post(
            `${META_GRAPH}/${igAccount.igUserId}/messages`,
            {
              recipient: { comment_id: c.id },
              message: {
                text: `Hey @${c.username || 'there'}! Here is the link you asked for on "${reel.title}": ${reel.repoLink}`,
              },
            },
            { params: { access_token: igAccount.accessToken } }
          );
          db.repliedCommentIds.push(c.id);
          db.dms.unshift({
            id: Date.now().toString(),
            from: 'AutoDM Bot',
            toUser: c.username || 'ig_user',
            reelId: reel.id,
            message: `Sent Instagram Auto-DM for "${reel.title}" (keyword: "${reel.triggerKeyword}")`,
            createdAt: new Date().toISOString(),
          });
          sent++;
          dirty = true;
        } catch (dmErr) {
          console.error('Auto-DM send error:', dmErr.response?.data?.error?.message || dmErr.message);
        }
      }
    } catch (pollErr) {
      console.error('Comment poll error:', pollErr.response?.data?.error?.message || pollErr.message);
    }
  }

  if (dirty) writeDB(db);
  return { checked, sent, reelsChecked: reelsWithIg.length };
}

// Manual trigger endpoint for checking comments & firing keyword Auto-DMs immediately
app.post('/api/automate/check-comments', async (req, res) => {
  const result = await checkInstagramComments();
  res.json({ ok: true, ...result });
});

// Background poller every 30s so keyword Auto-DM works automatically even on localhost
setInterval(() => {
  checkInstagramComments().catch(() => {});
}, 30000);

app.listen(PORT, () => {
  console.log(`🚀 Auto-DM Backend running on http://localhost:${PORT}`);
});
