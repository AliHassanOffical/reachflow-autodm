import React, { useState, useEffect } from 'react';
import {
  StyleSheet,
  Text,
  View,
  TextInput,
  TouchableOpacity,
  FlatList,
  SafeAreaView,
  Alert,
  ScrollView,
} from 'react-native';
import { StatusBar } from 'expo-status-bar';
import * as DocumentPicker from 'expo-document-picker';

// Change this to your machine's local IP when testing on a physical phone (e.g., http://192.168.1.5:4000)
const API_URL = 'http://localhost:4000';

export default function App() {
  const [tab, setTab] = useState('reels'); // 'reels' | 'upload' | 'dm'
  const [reels, setReels] = useState([]);
  const [dms, setDms] = useState([]);

  // Upload state
  const [title, setTitle] = useState('');
  const [repoLink, setRepoLink] = useState('');
  const [triggerKeyword, setTriggerKeyword] = useState('link');
  const [selectedVideo, setSelectedVideo] = useState(null);
  const [uploading, setUploading] = useState(false);

  // Comment state
  const [commentInputs, setCommentInputs] = useState({});

  // DM state
  const [dmInput, setDmInput] = useState('');

  const fetchReels = async () => {
    try {
      const res = await fetch(`${API_URL}/api/reels`);
      const data = await res.json();
      setReels(data.reels || []);
    } catch (e) {
      console.log('Fetch reels error:', e.message);
    }
  };

  const fetchDms = async () => {
    try {
      const res = await fetch(`${API_URL}/api/dm`);
      const data = await res.json();
      setDms(data.dms || []);
    } catch (e) {
      console.log('Fetch DMs error:', e.message);
    }
  };

  useEffect(() => {
    fetchReels();
    fetchDms();
  }, []);

  const pickVideo = async () => {
    const result = await DocumentPicker.getDocumentAsync({
      type: 'video/*',
      copyToCacheDirectory: true,
    });
    if (!result.canceled && result.assets?.length > 0) {
      setSelectedVideo(result.assets[0]);
    }
  };

  const uploadReel = async () => {
    if (!selectedVideo || !repoLink.trim()) {
      Alert.alert('Missing Info', 'Please select a video and enter a repository link.');
      return;
    }
    setUploading(true);
    try {
      const formData = new FormData();
      formData.append('title', title || 'New Reel');
      formData.append('repoLink', repoLink.trim());
      formData.append('triggerKeyword', triggerKeyword.trim() || 'link');
      formData.append('video', {
        uri: selectedVideo.uri,
        name: selectedVideo.name || 'reel.mp4',
        type: selectedVideo.mimeType || 'video/mp4',
      });

      const res = await fetch(`${API_URL}/api/reels`, {
        method: 'POST',
        body: formData,
        headers: { 'Content-Type': 'multipart/form-data' },
      });
      const data = await res.json();
      if (res.ok) {
        Alert.alert('Success', 'Reel uploaded to Telegram Cloud!');
        setTitle('');
        setRepoLink('');
        setSelectedVideo(null);
        fetchReels();
        setTab('reels');
      } else {
        Alert.alert('Upload Failed', data.error || 'Unknown error');
      }
    } catch (e) {
      Alert.alert('Error', e.message);
    } finally {
      setUploading(false);
    }
  };

  const sendComment = async (reelId) => {
    const text = (commentInputs[reelId] || '').trim();
    if (!text) return;
    try {
      const res = await fetch(`${API_URL}/api/reels/${reelId}/comments`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ user: 'viewer_1', text }),
      });
      const data = await res.json();
      setCommentInputs((prev) => ({ ...prev, [reelId]: '' }));
      if (data.autoDmSent) {
        Alert.alert('🤖 Auto-DM Triggered!', data.autoDmSent.message);
        fetchDms();
      } else {
        Alert.alert('Comment Posted', 'Your comment was added.');
      }
    } catch (e) {
      Alert.alert('Error', e.message);
    }
  };

  const sendDm = async () => {
    if (!dmInput.trim()) return;
    try {
      await fetch(`${API_URL}/api/dm`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ fromUser: 'viewer_1', message: dmInput.trim() }),
      });
      setDmInput('');
      fetchDms();
    } catch (e) {
      Alert.alert('Error', e.message);
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      <StatusBar style="light" />
      <View style={styles.header}>
        <Text style={styles.headerTitle}>AutoDM Reels</Text>
        <Text style={styles.headerSub}>Telegram Cloud + Bot Automation</Text>
      </View>

      <View style={styles.tabs}>
        {['reels', 'upload', 'dm'].map((t) => (
          <TouchableOpacity
            key={t}
            style={[styles.tabBtn, tab === t && styles.tabBtnActive]}
            onPress={() => setTab(t)}
          >
            <Text style={[styles.tabText, tab === t && styles.tabTextActive]}>
              {t === 'reels' ? '🎬 Reels' : t === 'upload' ? '⬆️ Upload' : '💬 Bot DM'}
            </Text>
          </TouchableOpacity>
        ))}
      </View>

      {tab === 'reels' && (
        <FlatList
          data={reels}
          keyExtractor={(item) => item.id}
          contentContainerStyle={styles.list}
          ListEmptyComponent={
            <Text style={styles.emptyText}>No reels yet. Go to Upload tab to add one!</Text>
          }
          renderItem={({ item }) => (
            <View style={styles.card}>
              <Text style={styles.cardTitle}>{item.title}</Text>
              <Text style={styles.cardMeta}>
                Trigger keyword: <Text style={styles.badge}>"{item.triggerKeyword}"</Text>
              </Text>
              <Text style={styles.cardMeta}>
                Telegram File ID: {item.telegramFileId ? '✅ Stored in Cloud' : '⏳ Local only'}
              </Text>
              <View style={styles.commentRow}>
                <TextInput
                  style={styles.input}
                  placeholder={`Comment "${item.triggerKeyword}" for auto-DM...`}
                  placeholderTextColor="#64748b"
                  value={commentInputs[item.id] || ''}
                  onChangeText={(txt) =>
                    setCommentInputs((prev) => ({ ...prev, [item.id]: txt }))
                  }
                />
                <TouchableOpacity style={styles.sendBtn} onPress={() => sendComment(item.id)}>
                  <Text style={styles.sendBtnText}>Send</Text>
                </TouchableOpacity>
              </View>
            </View>
          )}
        />
      )}

      {tab === 'upload' && (
        <ScrollView contentContainerStyle={styles.form}>
          <Text style={styles.label}>Reel Title</Text>
          <TextInput
            style={styles.inputFull}
            placeholder="e.g. Build a React Native App"
            placeholderTextColor="#64748b"
            value={title}
            onChangeText={setTitle}
          />

          <Text style={styles.label}>Repository / Resource Link</Text>
          <TextInput
            style={styles.inputFull}
            placeholder="https://github.com/..."
            placeholderTextColor="#64748b"
            value={repoLink}
            onChangeText={setRepoLink}
          />

          <Text style={styles.label}>Auto-DM Trigger Keyword</Text>
          <TextInput
            style={styles.inputFull}
            placeholder="link"
            placeholderTextColor="#64748b"
            value={triggerKeyword}
            onChangeText={setTriggerKeyword}
          />

          <TouchableOpacity style={styles.pickBtn} onPress={pickVideo}>
            <Text style={styles.pickBtnText}>
              {selectedVideo ? `📹 ${selectedVideo.name}` : '📁 Pick Reel Video'}
            </Text>
          </TouchableOpacity>

          <TouchableOpacity
            style={[styles.uploadBtn, uploading && { opacity: 0.6 }]}
            onPress={uploadReel}
            disabled={uploading}
          >
            <Text style={styles.uploadBtnText}>
              {uploading ? 'Uploading to Telegram Cloud...' : '🚀 Upload Reel'}
            </Text>
          </TouchableOpacity>
        </ScrollView>
      )}

      {tab === 'dm' && (
        <View style={styles.dmContainer}>
          <FlatList
            data={dms}
            keyExtractor={(item) => item.id}
            contentContainerStyle={styles.list}
            ListEmptyComponent={
              <Text style={styles.emptyText}>Send a DM like "link" or "repo" to test the bot!</Text>
            }
            renderItem={({ item }) => (
              <View
                style={[
                  styles.dmBubble,
                  item.from === 'AutoDM Bot' ? styles.dmBot : styles.dmUser,
                ]}
              >
                <Text style={styles.dmSender}>{item.from}</Text>
                <Text style={styles.dmText}>{item.message}</Text>
              </View>
            )}
          />
          <View style={styles.commentRow}>
            <TextInput
              style={styles.input}
              placeholder="Message AutoDM Bot (e.g. 'repo')..."
              placeholderTextColor="#64748b"
              value={dmInput}
              onChangeText={setDmInput}
            />
            <TouchableOpacity style={styles.sendBtn} onPress={sendDm}>
              <Text style={styles.sendBtnText}>Send</Text>
            </TouchableOpacity>
          </View>
        </View>
      )}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: '#0f172a' },
  header: { padding: 16, borderBottomWidth: 1, borderBottomColor: '#1e293b' },
  headerTitle: { fontSize: 22, fontWeight: '700', color: '#f8fafc' },
  headerSub: { fontSize: 12, color: '#94a3b8', marginTop: 2 },
  tabs: { flexDirection: 'row', borderBottomWidth: 1, borderBottomColor: '#1e293b' },
  tabBtn: { flex: 1, paddingVertical: 12, alignItems: 'center' },
  tabBtnActive: { borderBottomWidth: 2, borderBottomColor: '#38bdf8' },
  tabText: { color: '#94a3b8', fontWeight: '600' },
  tabTextActive: { color: '#38bdf8' },
  list: { padding: 16, gap: 12 },
  emptyText: { color: '#64748b', textAlign: 'center', marginTop: 40 },
  card: { backgroundColor: '#1e293b', padding: 14, borderRadius: 12, marginBottom: 12 },
  cardTitle: { color: '#f8fafc', fontSize: 16, fontWeight: '700', marginBottom: 4 },
  cardMeta: { color: '#94a3b8', fontSize: 13, marginBottom: 4 },
  badge: { color: '#38bdf8', fontWeight: '700' },
  commentRow: { flexDirection: 'row', gap: 8, marginTop: 8, paddingHorizontal: 4 },
  input: {
    flex: 1,
    backgroundColor: '#0f172a',
    color: '#f8fafc',
    paddingHorizontal: 12,
    paddingVertical: 8,
    borderRadius: 8,
    borderWidth: 1,
    borderColor: '#334155',
  },
  sendBtn: {
    backgroundColor: '#38bdf8',
    paddingHorizontal: 16,
    justifyContent: 'center',
    borderRadius: 8,
  },
  sendBtnText: { color: '#0f172a', fontWeight: '700' },
  form: { padding: 16 },
  label: { color: '#cbd5e1', fontSize: 14, fontWeight: '600', marginBottom: 6, marginTop: 12 },
  inputFull: {
    backgroundColor: '#1e293b',
    color: '#f8fafc',
    padding: 12,
    borderRadius: 8,
    borderWidth: 1,
    borderColor: '#334155',
  },
  pickBtn: {
    backgroundColor: '#1e293b',
    padding: 14,
    borderRadius: 8,
    alignItems: 'center',
    marginTop: 18,
    borderWidth: 1,
    borderColor: '#38bdf8',
  },
  pickBtnText: { color: '#38bdf8', fontWeight: '600' },
  uploadBtn: {
    backgroundColor: '#38bdf8',
    padding: 16,
    borderRadius: 8,
    alignItems: 'center',
    marginTop: 14,
  },
  uploadBtnText: { color: '#0f172a', fontWeight: '700', fontSize: 16 },
  dmContainer: { flex: 1, paddingBottom: 12 },
  dmBubble: { padding: 12, borderRadius: 10, marginBottom: 10, maxWidth: '85%' },
  dmBot: { backgroundColor: '#1e293b', alignSelf: 'flex-start' },
  dmUser: { backgroundColor: '#0284c7', alignSelf: 'flex-end' },
  dmSender: { color: '#94a3b8', fontSize: 11, marginBottom: 2 },
  dmText: { color: '#f8fafc', fontSize: 14 },
});
