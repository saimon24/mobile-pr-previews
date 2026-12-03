import type { ExpoConfig } from 'expo/config';
import previews from './previews.json';

const config: ExpoConfig = {
  name: 'PR Previews',
  slug: 'mobile-pr-previews',
  scheme: 'prpreviews',
  version: '1.0.0',
  orientation: 'portrait',
  icon: './assets/icon.png',
  userInterfaceStyle: 'light',
  platforms: ['ios'],
  ios: { bundleIdentifier: 'dev.galaxies.prpreviews', supportsTablet: true },
  plugins: [
    [
      '@codemagic/react-native-patch',
      { ios: { deploymentKey: previews.deploymentKey, downloadBaseUrl: previews.downloads, apiUrl: previews.server } },
    ],
  ],
};

export default config;
