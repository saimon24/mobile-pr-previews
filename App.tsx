import { useCallback, useEffect, useState } from 'react';
import { StatusBar } from 'expo-status-bar';
import { getLinkingURL, useLinkingURL } from 'expo-linking';
import { AppState, Pressable, StyleSheet, Text, View } from 'react-native';
import { checkNow, followPreview, keyFromLink, runningLabel } from './src/preview';

export default function App() {
  const link = useLinkingURL();
  const [running, setRunning] = useState('…');
  const [status, setStatus] = useState('');

  const check = useCallback(async () => {
    setStatus('Checking…');
    setStatus(await checkNow());
    setRunning(await runningLabel());
  }, []);

  // A scanned QR code switches to that pull request. Every check runs after the link was read.
  useEffect(() => {
    const key = keyFromLink(link ?? getLinkingURL() ?? '');
    (key ? followPreview(key) : Promise.resolve()).then(check);
  }, [link, check]);

  useEffect(() => {
    const sub = AppState.addEventListener('change', (state) => {
      if (state === 'active') void check();
    });
    return () => sub.remove();
  }, [check]);

  return (
    <View style={styles.screen}>
      <Text style={styles.title}>Hello from purple</Text>
      <Text testID="running">{running}</Text>
      <Text style={styles.small}>Preview build {process.env.EXPO_PUBLIC_PREVIEW_STAMP ?? 'none'}</Text>
      <Text style={styles.small}>{status}</Text>
      <Pressable style={styles.button} onPress={() => void followPreview(null).then(check)} testID="leave">
        <Text style={styles.buttonText}>Leave preview</Text>
      </Pressable>
      <StatusBar style="auto" />
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: '#a855f7', alignItems: 'center', justifyContent: 'center', gap: 12 },
  title: { fontSize: 28, fontWeight: '700' },
  small: { color: '#666' },
  button: { marginTop: 24, backgroundColor: '#111', paddingHorizontal: 20, paddingVertical: 12, borderRadius: 10 },
  buttonText: { color: '#fff', fontWeight: '600' },
});
