# ReachFlow (AutoDM) — Zero-Investment Reels Auto-Posting & Comment Auto-DM

A full-stack **Flutter + Node.js/Express** creator automation platform that lets you:
- Store reel videos for free on **Telegram Cloud** (private channel + bot)
- Publish reels to **Instagram Reels**, **Facebook Pages**, and **Telegram** with one click
- Automatically send **Instagram Private Reply DMs** when someone comments your trigger keyword (e.g. `"link"` or `"repo"`)
- Monitor your bot (`Bot Status`), connect multiple social platforms via **Meta OAuth 2.0**, and view live dashboard metrics

> **Tutorial Video:** [`docs/reachflow_tutorial.mp4`](docs/reachflow_tutorial.mp4) (1080p Full HD — YouTube-ready!)

---

## Architecture

```mermaid
flowchart LR
    U["Creator (ReachFlow Flutter App)"] -->|"1. Upload Video + Title + Bio + Keyword"| B["Node.js / Express Backend (:4000)"]
    B -->|"2. Store Video (Free Cloud)"| TG["Telegram Bot & Private Channel"]
    B -->|"3. Publish Reel (video_url)"| IG["Instagram Graph API"]
    B -->|"4. Publish Video"| FB["Facebook Page Graph API"]
    C["Viewer comments 'link'"] --> IG
    B -->|"5. Webhook / 30s Comment Poller"| IG
    B -->|"6. Send Private Reply Auto-DM"| C
```

---

## Folder Structure

```text
Auto dm/
├── backend/
│   ├── server.js            # Express API, Telegram Cloud, Meta OAuth, IG/FB Publish & Auto-DM Poller
│   ├── .env.example         # Environment variable template
│   └── package.json
├── flutter_app/
│   ├── lib/
│   │   ├── main.dart        # ReachFlow UI (Home, Reels, Upload, Bot Status, Connect)
│   │   └── widgets/
│   │       ├── brand_ui.dart       # Custom vector platform icons & curved-notch nav bar
│   │       └── splash_overlay.dart # Minimal loading screen
│   └── pubspec.yaml
├── docs/
│   ├── privacy-policy.html  # Meta App Review-ready Privacy Policy
│   ├── data-deletion.html   # Meta User Data Deletion instructions
│   ├── terms.html           # Terms of Service
│   ├── reachflow_tutorial.mp4 # 1080p YouTube setup tutorial video
│   └── screenshots/         # Redacted step-by-step setup screenshots
└── README.md
```

---

## Step-by-Step Setup Guide (Zero Investment)

### Step 1 — Create Telegram Bot & Private Cloud Channel
1. Open Telegram and message **`@BotFather`** → send `/newbot` → copy your **Bot Token**.
2. Create a **Private Telegram Channel** (e.g. `autodm`).
3. Add your bot as an **Admin** inside that channel (with permission to post videos).
4. Forward any message from the channel to **`@getidsbot`** or **`@userinfobot`** to get your **Channel ID** (starts with `-100...`).

---

### Step 2 — Create a Meta Developer App & Get App ID / Secret
1. Go to **[developers.facebook.com/apps](https://developers.facebook.com/apps)** (no credit card required — phone verification works).
2. Click **Create App → Other → Business** and name it (e.g. `autodm`).
3. In the left menu, open **App settings → Basic**.
4. Copy your **App ID** and click **Show** to copy your **App Secret** *(never share or commit your secret!)*.

![Meta App Settings — Basic](docs/screenshots/01_meta_app_settings.png)

---

### Step 3 — Add Instagram & Facebook Login Products
1. Open your Meta App **Dashboard**.
2. Under **Available products**, click **Set Up** on:
   - **Instagram**
   - **Facebook Login for Business**

![Meta Dashboard — Available Products](docs/screenshots/02_meta_dashboard_products.png)

---

### Step 4 — Configure OAuth Redirect Settings
1. In the left menu, go to **Facebook Login for Business → Settings**.
2. Note for **Development Mode**: Meta automatically allows `http://localhost` redirects — you do **not** need to add `http://localhost:4000/auth/meta/callback` manually here.
3. Later, when you deploy to a public HTTPS domain, add `https://your-domain.com/auth/meta/callback` under **Valid OAuth Redirect URIs** and click **Save Changes**.

![Facebook Login for Business — Settings](docs/screenshots/03_oauth_redirect_settings.png)

---

### Step 5 — Create a Facebook Page & Link Your Instagram Account
Meta Graph API requires **one Facebook Page** linked to a **Professional (Creator/Business) Instagram account**.

1. Create a Facebook Page at **[facebook.com/pages/create](https://www.facebook.com/pages/create)** (choose **Digital creator** or **Business**).
2. Open **Facebook Page Settings → Linked Accounts → Instagram** and click **Connect account**.

![Facebook Page — Connect Instagram](docs/screenshots/04_fb_connect_instagram.png)

3. Log in with your Instagram account and keep **`Allow access to Instagram messages in Inbox`** toggled **ON**. Once connected, you'll see your Instagram `@username` linked to your Page:

![Facebook Page — Instagram Linked](docs/screenshots/05_fb_instagram_linked.png)

---

### Step 6 — Generate Access Token (`business_management` is Required!)
1. Open **[developers.facebook.com/tools/explorer](https://developers.facebook.com/tools/explorer)**.
2. Select your Meta App (`autodm`).
3. Under **Permissions**, add:
   - `public_profile`
   - **`business_management`** *(critical! Without this, `me/accounts` returns `[]` on New Pages Experience!)*
   - `pages_show_list`, `pages_read_engagement`, `pages_manage_posts`
   - `instagram_basic`, `instagram_content_publish`, `instagram_manage_comments`, `instagram_manage_messages`
4. Click **Generate Access Token** → select **Opt in to all current and future Businesses & Pages** → **Save**.
5. Test with `GET me/accounts` — you should see your Page ID and name!

![Graph API Explorer — me/accounts response](docs/screenshots/06_graph_api_explorer.png)

---

### Step 7 — Connect Accounts & Configure `backend/.env`
1. Copy the template:
   ```bash
   cp backend/.env.example backend/.env
   ```
2. Fill in your credentials in `backend/.env`:
   ```env
   PORT=4000
   TELEGRAM_BOT_TOKEN=your_bot_token_from_botfather
   TELEGRAM_CHANNEL_ID=-100xxxxxxxxxx
   META_APP_ID=your_meta_app_id
   META_APP_SECRET=your_meta_app_secret
   META_REDIRECT_URI=http://localhost:4000/auth/meta/callback
   META_WEBHOOK_VERIFY_TOKEN=reachflow_verify_2026
   ```
3. Start the backend server:
   ```bash
   cd backend
   npm install
   npm start
   ```
4. Connect Instagram & Facebook by opening **ReachFlow → Connect**, pasting your `EAA...` token from Step 6, and clicking **Connect**. *(Our backend automatically upgrades it to a **60-day long-lived token** and stores it securely in `backend/data.json`.)*

---

### Step 8 — Run the ReachFlow Flutter App
```bash
cd flutter_app
flutter pub get
flutter run -d web-server --web-port=8088 --web-hostname=0.0.0.0
```
Open **[http://localhost:8088](http://localhost:8088)** in your browser!

![ReachFlow — Home Dashboard](docs/screenshots/08_reachflow_dashboard.png)

**Upload Flow:**
1. Pick a reel video (keep under **20 MB** so Telegram `getFile` can serve it to Instagram Reels API).
2. Add **Title** & **Bio / Caption**.
3. Set your **Auto-DM Link** & **Trigger Keyword** (e.g. `link`).
4. Choose **Post Now** or schedule (`In 15 mins`, `In 1 hour`, `In 24 hours`, or **Custom Date & Time**).
5. Select target platforms (**Instagram**, **Facebook**, **Telegram**, etc.) and click **Publish Now**!

---

### Step 9 — Testing & Going Public (App Mode: Live + App Review)

#### Option A — Quick Testing in Development Mode
Add your second Instagram account under **App roles → Roles → Instagram Testers**, then accept the invite on a desktop browser at `instagram.com/accounts/manage_access/` → **Tester Invites**.

![Meta App Roles — Instagram Testers](docs/screenshots/07_meta_app_roles.png)

#### Option B — Public Users (Every Comment Triggers Auto-DM)
1. Host your backend on a free HTTPS URL (e.g. **Cloudflare Tunnel**, **Render**, or **Vercel**):
   ```bash
   cloudflared tunnel --url http://localhost:4000
   ```
2. In Meta Dashboard → **App settings → Basic**, fill in:
   - **Privacy Policy URL:** `https://your-https-url/privacy-policy`
   - **Terms of Service URL:** `https://your-https-url/terms`
   - **User Data Deletion URL:** `https://your-https-url/data-deletion`
3. Toggle **App Mode** from **Development → Live**.
4. In **App Review → Permissions and Features**, click **Request advanced access** for:
   - `instagram_manage_comments`
   - `instagram_manage_messages`
   *(Meta App Review is free and requires a short screen-recording demo.)*

> **Live Webhook:** Point Meta Webhooks (`instagram` → `comments`) to `https://your-https-url/webhook/meta` with verify token `reachflow_verify_2026`. Even without a public webhook, the built-in **30-second comment poller** handles Auto-DMs locally!

---

## Security Notice
- **Never commit** `backend/.env` or `backend/data.json` (both are ignored in `.gitignore`).
- If you ever accidentally share an App Secret or token in a screenshot, immediately click **Reset** in Meta Dashboard → **App settings → Basic**.

---

## License
MIT License — free for personal and creator use.
