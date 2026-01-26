# Pub Dashboard

A Flutter app for monitoring pub keg scale data from [pub.kotrzina.cz](https://pub.kotrzina.cz).

> **100% Vibecoded** - This entire app was built using AI-assisted development with [Claude Code](https://claude.ai/code).

## Features

- **Pub Status** - Real-time open/closed status
- **Beer Level** - Remaining beers with progress bar and active keg selector
- **Bank Balance** - Account balance and recent transactions (authenticated)
- **Warehouse Inventory** - Keg counts by size with +/- controls (authenticated)
- **AI Chat** - Conversational AI assistant (authenticated)
- **BLE Pairing** - Connect to PanBotka ESP32 scale device
- **Auto-refresh** - Data updates every 15 seconds (pauses when app is suspended)
- **Localization** - Czech and English language support

## Platforms

- macOS
- Android

## Development

```bash
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run tests
flutter test

# Run on specific platform
flutter run -d macos
flutter run -d android
flutter run -d chrome
```

## Architecture

**State Management**: Riverpod with `AutoDisposeAsyncNotifierProvider`

**Data Flow**:
1. `ApiService` fetches JSON from the backend API
2. `DashboardData` model parses the response
3. `DashboardNotifier` manages state and refresh logic
4. Widgets consume state via `ref.watch(dashboardProvider)`

**Key Providers**:
- `dashboardProvider` - Main dashboard data with auto-refresh
- `chartProvider` - Historical chart data
- `bleProvider` - Bluetooth connection state
- `authProvider` - Authentication token management
- `chatMessagesProvider` - AI chat message history
- `appLifecycleProvider` - App suspend/resume state

## Deployment

Deployment is automated via GitHub Actions (`.github/workflows/deploy.yml`).

### Triggers

- **Tag push**: Push a tag starting with `v` (e.g., `v1.0.0`)
- **Manual**: Run workflow from GitHub Actions UI, selecting platform (`all`, `android`, or `macos`)

### Pipeline

1. **Test** - Runs `flutter analyze` and `flutter test`
2. **Build & Deploy Android** - Builds app bundle, uploads to Google Play (internal track)
3. **Build & Deploy macOS** - Builds, signs, notarizes, uploads to App Store Connect

### Required Secrets

**Android:**
| Secret | Description |
|--------|-------------|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded upload keystore |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_PASSWORD` | Key password |
| `ANDROID_KEY_ALIAS` | Key alias |
| `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` | Google Play API service account JSON |

**macOS:**
| Secret | Description |
|--------|-------------|
| `MACOS_CERTIFICATE_BASE64` | Base64-encoded Developer ID Application certificate (.p12) |
| `MACOS_CERTIFICATE_PASSWORD` | Certificate password |
| `MACOS_INSTALLER_CERTIFICATE_BASE64` | Base64-encoded 3rd Party Mac Developer Installer certificate (.p12) |
| `MACOS_INSTALLER_CERTIFICATE_PASSWORD` | Installer certificate password |
| `KEYCHAIN_PASSWORD` | Temporary keychain password |
| `APPLE_TEAM_ID` | Apple Developer Team ID |
| `APPLE_DEVELOPER_NAME` | Developer name for signing |
| `APPLE_ID` | Apple ID email |
| `APPLE_APP_SPECIFIC_PASSWORD` | App-specific password for notarization |
