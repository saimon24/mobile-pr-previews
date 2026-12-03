// Which pull request this phone is showing, and how it gets there.
import AsyncStorage from '@react-native-async-storage/async-storage';
import { clearInitialURL } from 'expo-linking';
import { TurboModuleRegistry } from 'react-native';

const STORAGE_KEY = 'preview-key';

/** The Patch SDK, or null in development and Expo Go, where updates don't run. */
function patchSdk(): typeof import('@codemagic/react-native-patch') | null {
  if (__DEV__ || !TurboModuleRegistry.get('NativeCodemagicPatch')) return null;
  return require('@codemagic/react-native-patch');
}

/** prpreviews://preview/dep_… → the deployment key, anything else → null. */
export function keyFromLink(link: string): string | null {
  return /^prpreviews:\/\/preview\/(dep_[0-9a-f]{32})\/?$/.exec(link)?.[1] ?? null;
}

/** Follow a pull request. null goes back to the version built into the app. */
export async function followPreview(key: string | null): Promise<void> {
  // iOS keeps the link that opened the app. Without this, every restart would follow it again.
  clearInitialURL();
  if (key) await AsyncStorage.setItem(STORAGE_KEY, key);
  else await AsyncStorage.removeItem(STORAGE_KEY);
}

/** Looks for an update and restarts into it. Resolves with a short status for the screen. */
export async function checkNow(): Promise<string> {
  const patch = patchSdk();
  if (!patch) return 'Updates only run in a release build';
  const deploymentKey = (await AsyncStorage.getItem(STORAGE_KEY)) ?? undefined;
  const result = await patch.sync({ deploymentKey, installMode: patch.InstallMode.IMMEDIATE });
  return result.failure ? `Error: ${result.failure.message}` : result.status;
}

/** What is running right now. */
export async function runningLabel(): Promise<string> {
  const meta = await patchSdk()?.getRunningBundleUpdateMetadata();
  return meta ? `${meta.releaseNotes ?? meta.label}` : 'Built-in version';
}
