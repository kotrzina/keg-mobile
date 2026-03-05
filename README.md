# Keg Scale Mobile

A Flutter app for monitoring pub keg scale data.

> **100% Vibecoded** - This entire app was built using AI-assisted development with Claude Code.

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
- Web (Docker)

## Configuration

The app requires a compatible backend API. Set the `API_BASE_URL` compile-time constant:

```bash
# Development
flutter run -d macos --dart-define=API_BASE_URL=https://your-server.com
flutter run -d android --dart-define=API_BASE_URL=https://your-server.com

# Release builds
flutter build apk --dart-define=API_BASE_URL=https://your-server.com
flutter build macos --dart-define=API_BASE_URL=https://your-server.com
```

## Development

```bash
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run tests
flutter test

# Run on specific platform (with API URL)
flutter run -d macos --dart-define=API_BASE_URL=https://your-server.com
flutter run -d android --dart-define=API_BASE_URL=https://your-server.com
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

Deployment is automated via GitHub Actions. See [.github/DEPLOYMENT.md](.github/DEPLOYMENT.md) for setup instructions.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
