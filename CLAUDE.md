# CLAUDE.md

This file provides guidance to Claude Code when working with code in this repository.

## Build & Development Commands

```bash
flutter pub get              # Install dependencies
flutter analyze              # Run static analysis
flutter test                 # Run all tests
flutter test test/widget_test.dart  # Run single test file
flutter run -d macos         # Run on macOS
flutter run -d android       # Run on Android
flutter run -d chrome        # Run on web
```

**Note**: The user runs the app themselves. Do not attempt to run `flutter run`.

## Architecture

This is a Flutter app displaying pub keg scale data from the backend API.

**State Management**: Riverpod with `AutoDisposeAsyncNotifierProvider` for automatic cleanup. The `dashboardProvider` fetches data and auto-refreshes every 15 seconds. Dashboard also watches `authProvider` to refresh when auth state changes (ensures fresh data after saved token is loaded on app startup).

**Data Flow**:
- `ApiService` fetches JSON from the API
- `DashboardData` model parses the nested `scale` object containing pub status, warehouse, and bank data
- `DashboardNotifier` manages state and refresh logic
- Widgets consume state via `ref.watch(dashboardProvider)`

**API Structure Note**: All data is nested under `scale` in the API response. The `DashboardData` class provides convenience getters (`pub`, `warehouse`, `bankBalance`, `bankTransactions`, `btDevices`) for cleaner access.

**Dashboard Layout** (in order):
1. `PubStatusCard` - Open/closed status with emoji (🍺/😴)
2. `BeerLevelCard` - Beers remaining with animated progress bar and active keg selector (authenticated users only)
3. `BtDevicesCard` - Bluetooth devices detected by backend, with user's own presence row at top when in pub (authenticated users only)
4. `BankCard` - Bank balance and recent transactions (authenticated users only)
5. `WarehouseCard` - Keg inventory with full-width rows per keg size (authenticated users only)

## UI Design

**Color Palette**:
| Purpose | Light Mode | Dark Mode |
|---------|------------|-----------|
| Primary (amber) | `#F59E0B` | `#FBBF24` |
| Secondary (green) | `#10B981` | `#34D399` |
| Tertiary (blue) | `#0EA5E9` | `#38BDF8` |
| Error (red) | `#EF4444` | `#F87171` |
| Background | `#FAFAF9` | `#0C0A09` |
| Surface (cards) | `#FFFFFF` | `#1C1917` |
| On Surface | `#1C1917` | `#FAFAF9` |
| On Surface Variant | `#57534E` | `#D6D3D1` |

**Card Styling**:
- Border radius: 20px
- Subtle border: 1px with 0.08 opacity
- No elevation (flat design)
- Content rows: 16px border radius

**Emoji Usage**:
| Location | Emoji | Purpose |
|----------|-------|---------|
| Pub Open | 🍺 | Status indicator |
| Pub Closed | 😴 | Status indicator |
| Beer Level | 🍻 | Card header |
| Low Stock | ⚠️ | Warning indicator |
| BT Devices | 👥 | Card header |
| User in Pub | 👋 | Presence indicator |
| Known Device | ✅ | Device status |
| Unknown Device | ❓ | Device status |
| Bank | 🏦 | Card header |
| Money In | 💰 | Transaction type |
| Money Out | 💸 | Transaction type |
| Warehouse | 📦 | Card header |
| Chat | 🤖 | AppBar and empty state |
| BLE Found | ✅ | Pairing dialog |
| BLE Pairing | 📱 | Pairing dialog |
| BLE Bonded | 🔗 | Pairing dialog |
| BLE Error | ❌ | Pairing dialog |

**Animations**:
- Progress bar: 300ms width animation with `Curves.easeOutCubic`
- Last seen colors: green (<10min), amber (10-15min), red (15min+)
- Last seen timers: synchronized via shared `tickProvider` (all update simultaneously)

**BeerLevelCard Progress Bar**:
- Progress calculated as `beersLeft / (activeKeg * 2)` where activeKeg is in liters
- Each liter = 2 beers (0.5L per beer), so a 10L keg holds 20 beers
- Uses `LayoutBuilder` to get explicit width constraints for proper rendering
- Gradient fill: red when low stock, amber otherwise
- 16px height with 8px border radius and subtle glow shadow
- Animated width changes over 300ms with `Curves.easeOutCubic`

**Scale Data Notes**:
- Weight from API is in grams, displayed in kg (divided by 1000, formatted to 2 decimals e.g. "24.35 kg")
- Low stock warning is not displayed in the UI

**Charts** (not displayed in main dashboard, but infrastructure exists):
- `fl_chart` library for line chart visualization
- `chartProvider` fetches data from `/api/scale/chart?metric=scale_beers_left&interval=<interval>`
- `chartIntervalProvider` manages selected interval state
- Interval options: Session (ted), 3h, 12h, 1d, 3d, 1w, 2w (max)
- Features: curved line, gradient fill, touch tooltips, interval selector chips

**Chart Files**:
- `lib/models/chart_model.dart` - `ChartDataPoint` with `label` (time) and `value` (beers)
- `lib/providers/chart_provider.dart` - `ChartInterval` enum, `chartIntervalProvider`, `chartProvider`
- `lib/widgets/beer_chart_card.dart` - `BeerChartCard` line chart with interval selector

**BLE Connectivity**:
- `flutter_blue_plus` package for BLE central role (scanning, connecting)
- Native Android `BluetoothLeAdvertiser` for BLE peripheral role (advertising) via MethodChannel
- `BleService` wraps `flutter_blue_plus` for scanning and connecting to BLE devices
- `BleNotifier` (StateNotifier) manages connection state with `bleProvider`
- Target device: "PanBotka" (ESP32)
- 10-second scan timeout
- UI: Bluetooth icon always visible in AppBar (authenticated users only), opens `BleScanDialog` for pairing
- Platform utilities: `isAndroid`, `isApplePlatform` for platform-specific behavior
- Bonded device detection: `findBondedPanBotka()` checks Android bonded list, `verifyExistingBond()` tests iOS/macOS pairing via characteristic read
- Android-only: `removeBond()` allows removing existing bond to re-pair device

**BLE Constants**:
- Device name: `PanBotka`
- PanBotka Service UUID: `4fafc201-1fb5-459e-8fcc-c5c9c331914b`
- PanBotka Characteristic UUID: `beb5483e-36e1-4688-b7f5-ea07361b26a8` (readable/writable, requires encryption)
- Phone Presence UUID: `a1b2c3d4-e5f6-7890-abcd-ef1234567890` (used for phone advertising, different from PanBotka's)

**BLE Pairing Flow**:
1. User taps Bluetooth icon in AppBar, opening `BleScanDialog`
2. Dialog immediately starts scanning (shows "Searching..." for minimum 2 seconds)
3. App scans for devices matching name "PanBotka" OR advertising the service UUID
4. If device found → shows green icon with "tap to pair" prompt
5. If not found after timeout → shows error with retry button
6. User taps to pair → app connects and reads encrypted characteristic (triggers OS pairing dialog)
7. Dialog shows "Accept pairing request" info with Done button
8. User accepts OS pairing prompt and taps Done to dismiss dialog

**BLE Connection States** (`BleConnectionStatus`):
| State | Description |
|-------|-------------|
| `disconnected` | Idle, ready to scan |
| `scanning` | Searching for PanBotka device |
| `deviceFound` | Device discovered, waiting for user to initiate pairing |
| `alreadyBonded` | Device is already paired (detected via bonded list on Android, characteristic read on iOS/macOS) |
| `connecting` | Initiating BLE connection |
| `pairing` | Connected, waiting for user to accept OS pairing dialog |
| `error` | Error occurred (with message) |

**BLE Error Messages**:
| Condition | Message |
|-----------|---------|
| Bluetooth not supported | "Bluetooth is not supported on this device" |
| Bluetooth off | "Please enable Bluetooth" |
| Permission denied | "Bluetooth permission denied. Please grant permission in Settings." |
| Bluetooth turning on | "Bluetooth is turning on, please wait" |
| Bluetooth unavailable | "Bluetooth is not available" |
| Device not found | "PanBotka device not found. Make sure you're nearby." |
| Connection failed | "Connection failed. Please try again." |

**BLE Files**:
- `lib/models/ble_model.dart` - `BleConnectionStatus` enum and `BleState` class
- `lib/services/ble_service.dart` - Low-level BLE operations (scan, connect, disconnect)
- `lib/providers/ble_provider.dart` - State management with Riverpod (`scanForDevice`, `startPairing`)
- `lib/widgets/ble_scan_dialog.dart` - Auto-scanning pairing dialog with 2-second minimum scan display

**BLE Presence Detection** (deprecated, superseded by Background Presence Scanning):
- Passive background scanning to detect when PanBotka device is nearby
- 3-second scans every 30 seconds (battery-efficient)
- Auto-pauses when: app is backgrounded, user is not authenticated, or pairing flow is active
- Uses `BleService.isTargetDevice()` for consistent device matching
- Updates `isBonded` state when device is detected as already bonded

**BLE Presence Files**:
- `lib/models/ble_presence_model.dart` - `PresenceStatus` enum and `BlePresenceState` class
- `lib/providers/ble_presence_provider.dart` - `blePresenceProvider` with periodic scanning logic

**AI Chat**:
- `ChatScreen` provides conversational AI interface (requires authentication)
- `chatMessagesProvider` manages message list with `ChatNotifier`
- `chatLoadingProvider` tracks when awaiting AI response
- Features: message bubbles (user right, bot left), typing indicator (animated dots), auto-scroll
- Posts to `/api/ai/chat` endpoint with full conversation history
- Error handling via SnackBar notifications

**Chat Files**:
- `lib/models/chat_model.dart` - `ChatMessage` with `text`, `from` fields and factories
- `lib/providers/chat_provider.dart` - `chatMessagesProvider`, `chatLoadingProvider`, `ChatNotifier`
- `lib/screens/chat_screen.dart` - Full chat UI with input bar and message list

**App Lifecycle Management**:
- `AppLifecycleNotifier` observes Flutter app lifecycle via `WidgetsBindingObserver`
- `appLifecycleProvider` exposes current `AppLifecycleState`
- Dashboard auto-refresh pauses when app is suspended, resumes when app is resumed
- Ensures efficient battery usage and prevents unnecessary network calls

**Localization**:
- Supports Czech (cs) and English (en) languages
- Translation files: `lib/l10n/app_cs.arb`, `lib/l10n/app_en.arb`
- Auto-generated: `lib/l10n/app_localizations.dart`, `app_localizations_cs.dart`, `app_localizations_en.dart`
- Access via `AppLocalizations.of(context)!`

**Warehouse Management**:
- `WarehouseCard` displays keg inventory in full-width rows (one keg size per row)
- Each row shows: keg size (left), count (right), +/- buttons at edges (authenticated only)
- Buttons only visible when user has valid auth token (via `authProvider`)
- Each keg size (10L, 15L, 20L, 30L, 50L) can be incremented/decremented independently
- Minus button disabled when count is 0
- Optimistic UI: buttons respond immediately, changes are debounced (400ms) before API calls
- While API calls are in-flight, count is replaced with a spinner to avoid sync issues with auto-refresh
- Uses `POST /api/scale/warehouse` endpoint with `{"keg": size, "way": "up"|"down"}`
- After update, dashboard auto-refreshes to show new counts
- Total beers count badge is not displayed

**Authentication Persistence**:
- Password is persisted locally using `shared_preferences`
- On app startup, saved password is loaded and re-validated against the API
- Saved password is only cleared on explicit 401 response (not on network errors)
- Password is saved only after successful API validation (204 response)
- `AuthState.isLoading` tracks initialization state during startup
- Stored under key `auth_token` in SharedPreferences

**Auth Files**:
- `lib/providers/auth_provider.dart` - `AuthState`, `AuthNotifier`, `authProvider`, `authTokenProvider`

**Bluetooth Devices**:
- `BtDevicesCard` displays nearby Bluetooth devices detected by the backend
- Header shows 👥 emoji with device count badge (blue themed)
- User's own presence row shown at top when in pub (Android only, 👋 emoji, green highlighted row with glow border)
- Known devices shown with ✅ emoji prefix
- Unknown devices collapsed in `ExpansionTile` with ❓ emoji prefix
- Each row displays: device name and time since last seen (live updating every second)
- Last seen format: two highest time units (e.g., "2m14s", "1h23m", "3d12h")
- Last seen color-coded: green (<1min), amber (<5min), gray (older)
- `_LiveLastSeen` widget uses Timer to update display every second
- Tap on any device (when authenticated) to rename it via dialog (shows RSSI in monospace)
- Uses `PUT /api/device/rename` endpoint to update device names

**BT Devices Files**:
- `lib/models/dashboard_model.dart` - `BtDevice` class with `name`, `identityAddress`, `rssi`, `known`, `lastSeen` fields; `btDevicesLastOk` timestamp
- `lib/widgets/bt_devices_card.dart` - Card widget with user presence row, last sync time, expandable unknown devices, rename dialog, `_LiveLastSeen` timer widget

**Background Presence Detection** (Android only):
- Uses BLE advertising to make the phone visible to PanBotka ESP32 device
- PanBotka scans for all BLE devices and uses the stored IRK to resolve the phone's RPA
- Auto-starts when user is authenticated (no manual toggle needed)
- Hybrid approach: Native MainActivity advertising runs continuously while app is alive, native WorkManager provides periodic advertising bursts when app is killed
- Pauses during active BLE pairing flow to avoid conflicts
- Tracks "in pub" state based on device detection (2-minute timeout before considered "not in pub")
- More battery-efficient than scanning: phone transmits on a schedule then sleeps, vs constantly listening

**Architecture**:
```
Phone → advertises BLE → PanBotka → detects RPA → resolves via IRK → Backend
```

**RPA Detection Requirements**:
1. Phone must be **bonded** with PanBotka (via BLE pairing flow)
2. During bonding, phone's IRK (Identity Resolving Key) is shared with PanBotka
3. When phone advertises, Android uses RPA (Resolvable Private Address)
4. PanBotka scans for advertising devices and uses stored IRKs to resolve RPAs
5. If RPA resolves to a known IRK, PanBotka identifies the device and reports to backend

**Presence Detection Behavior Matrix**:
| Scenario | Detection Method | Advertising Pattern |
|----------|------------------|---------------------|
| App open (foreground) | Native MainActivity advertising | Continuous |
| App in background | Native advertising + Foreground service | Continuous |
| Screen off (app in memory) | Native advertising + Foreground service | Continuous (1-5 min reliable) |
| Force quit (app killed) | WorkManager (`PresenceScanWorker`) | 30-sec burst every 15 min |
| Phone restart | BootReceiver → WorkManager | 30-sec burst every 15 min |

**BLE Advertising Settings**:
- **Mode:** `ADVERTISE_MODE_LOW_LATENCY` (fastest advertising interval)
- **TX Power:** `ADVERTISE_TX_POWER_HIGH` (maximum range)
- **Timeout:** 0 (indefinite, until stopped)
- **Connectable:** true
- **Service UUID:** `a1b2c3d4-e5f6-7890-abcd-ef1234567890` (unique phone presence UUID, not PanBotka's)
- **Include device name:** No (saves packet space)

**Presence Scan States** (`PresenceScanStatus`):
| State | Description |
|-------|-------------|
| `idle` | Not advertising, service stopped |
| `starting` | Starting foreground service |
| `scanning` | Actively advertising in background |
| `stopping` | Stopping foreground service |
| `error` | Error occurred (with message) |

**Presence Scan UI**:
- User presence shown as highlighted row at top of `BtDevicesCard` (Android only, when in pub)
- Shows "You're in the pub" label with RSSI signal strength
- Displays user's nickname with tap-to-edit functionality
- Nickname can only be changed when in the pub
- Nickname is sent to backend with each presence announcement

**Presence Scan Files**:
- `lib/models/presence_scan_model.dart` - `PresenceScanStatus` enum and `PresenceScanState` class (includes `isInPub`, `nickname`)
- `lib/services/presence_scan_service.dart` - `PresenceScanTaskHandler` keep-alive for foreground service, `PresenceScanForegroundService` for service management
- `lib/services/persistent_presence_service.dart` - Flutter MethodChannel bridge to native advertising and WorkManager
- `lib/providers/presence_scan_provider.dart` - `presenceScanProvider`, `PresenceScanNotifier` with auto-start, native BLE advertising via MethodChannel, nickname management

**Native BLE Advertising** (recommended approach):
- Uses native Android `BluetoothLeAdvertiser` API directly via MethodChannel
- More reliable than Flutter packages (e.g., `flutter_ble_peripheral` has bugs where it reports success but doesn't actually broadcast)
- `MainActivity.kt` manages advertising lifecycle with `startNativeAdvertising()` and `stopNativeAdvertising()`
- Foreground service acts as keep-alive to prevent app from being killed
- Periodic check every 30 seconds ensures advertising is still running, restarts if stopped
- Pauses advertising during BLE pairing flow to avoid conflicts

**Native Android Presence Files**:
- `android/app/src/main/kotlin/cz/kotrzina/keg_scale_mobile/MainActivity.kt` - Native BLE advertising via `BluetoothLeAdvertiser`, MethodChannel handlers
- `android/app/src/main/kotlin/cz/kotrzina/keg_scale_mobile/PresenceScanWorker.kt` - WorkManager CoroutineWorker for 30-second BLE advertising bursts when app is killed
- `android/app/src/main/kotlin/cz/kotrzina/keg_scale_mobile/PresenceBootReceiver.kt` - BroadcastReceiver that re-enqueues WorkManager job after boot/app update

**Native Advertising MethodChannel Methods**:
| Method | Description |
|--------|-------------|
| `startNativeAdvertising` | Start BLE advertising, returns `true` on success |
| `stopNativeAdvertising` | Stop BLE advertising |
| `isNativeAdvertising` | Check if currently advertising |
| `startPersistentScanning` | Start WorkManager for background bursts |
| `stopPersistentScanning` | Stop WorkManager |
| `isIgnoringBatteryOptimizations` | Check if app is exempted from battery optimization |
| `requestBatteryOptimizationExemption` | Open system dialog to request battery optimization exemption |

**Native WorkManager Details**:
- Uses `PeriodicWorkRequestBuilder` with 15-minute interval (Android minimum)
- Worker performs 30-second BLE advertising burst with phone presence UUID
- Uses `BluetoothLeAdvertiser` API with `ADVERTISE_MODE_BALANCED`
- PanBotka detects the advertising and resolves the device using stored IRK
- Reads auth token and enabled flag from Flutter SharedPreferences

**Presence Scan SharedPreferences Keys** (shared between Flutter and native):
| Key | Purpose |
|-----|---------|
| `flutter.auth_token` | Auth token for API calls |
| `flutter.presence_nickname` | User's nickname for presence announcements |
| `flutter.presence_scan_enabled` | Flag for native code to check if advertising should run |

## Target Platforms

iOS, macOS, and Android.

**Network permissions**:
- `macos/Runner/*.entitlements` - `com.apple.security.network.client`
- `android/app/src/main/AndroidManifest.xml` - `INTERNET` permission

**Bluetooth permissions**:
- `ios/Runner/Info.plist` - `NSBluetoothAlwaysUsageDescription`, `NSBluetoothPeripheralUsageDescription`
- `macos/Runner/*.entitlements` - `com.apple.security.device.bluetooth`
- `macos/Runner/Info.plist` - `NSBluetoothAlwaysUsageDescription`
- `android/app/src/main/AndroidManifest.xml` - `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`, `BLUETOOTH_ADVERTISE`, `BLUETOOTH`, `BLUETOOTH_ADMIN`, `ACCESS_FINE_LOCATION` (legacy)

**Android background service permissions**:
- `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_CONNECTED_DEVICE` - Required for foreground service keep-alive
- `POST_NOTIFICATIONS` - Required to show foreground service notification (Android 13+)
- `RECEIVE_BOOT_COMPLETED` - Re-enqueue WorkManager after device boot
- `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` - Request exemption from Doze mode

## App Icon

The app icon is a robot holding a beer. Source image: `img.png` (1024x1024) in project root.

**Icon locations**:
- iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/` (20px to 1024px)
- macOS: `macos/Runner/Assets.xcassets/AppIcon.appiconset/` (16px to 1024px)
- Android: `android/app/src/main/res/mipmap-*/ic_launcher.png` (48px to 192px)
- Web/PWA: `web/icons/` (192px, 512px, maskable variants), `web/favicon.png` (16px)

**To regenerate icons** (after updating `img.png`):
```bash
# iOS icons
sips -z 20 20 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@1x.png
sips -z 40 40 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@2x.png
sips -z 60 60 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@3x.png
sips -z 29 29 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@1x.png
sips -z 58 58 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@2x.png
sips -z 87 87 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@3x.png
sips -z 40 40 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@1x.png
sips -z 80 80 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@2x.png
sips -z 120 120 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@3x.png
sips -z 120 120 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@2x.png
sips -z 180 180 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@3x.png
sips -z 76 76 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@1x.png
sips -z 152 152 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@2x.png
sips -z 167 167 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-83.5x83.5@2x.png
sips -z 1024 1024 img.png --out ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png

# macOS icons
sips -z 16 16 img.png --out macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_16.png
sips -z 32 32 img.png --out macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_32.png
sips -z 64 64 img.png --out macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_64.png
sips -z 128 128 img.png --out macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_128.png
sips -z 256 256 img.png --out macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_256.png
sips -z 512 512 img.png --out macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_512.png
sips -z 1024 1024 img.png --out macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png

# Android launcher icons
sips -z 48 48 img.png --out android/app/src/main/res/mipmap-mdpi/ic_launcher.png
sips -z 72 72 img.png --out android/app/src/main/res/mipmap-hdpi/ic_launcher.png
sips -z 96 96 img.png --out android/app/src/main/res/mipmap-xhdpi/ic_launcher.png
sips -z 144 144 img.png --out android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png
sips -z 192 192 img.png --out android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png

flutter clean
```

## Deployment

Automated via GitHub Actions (`.github/workflows/deploy.yml`).

**Triggers**:
- Push to `main` branch
- Push tag starting with `v` (e.g., `v1.0.0`)
- Manual workflow dispatch

**Pipeline**:
1. Test job runs `flutter analyze` and `flutter test`
2. Build Android APK (uploaded as workflow artifact)
3. Build & Push Docker image to GitHub Container Registry (GHCR)
4. Create GitHub Release with APK attached (only on `v*` tag push)

**Releasing a new version**:
1. Update `version` in `pubspec.yaml` (line 19) — format: `X.Y.Z+build`
2. Commit, then tag: `git tag v1.0.1 && git push origin v1.0.1`
3. CI builds the APK and creates a GitHub Release with it attached

**Required Secrets**: `API_BASE_URL` (for Android build). See `.github/DEPLOYMENT.md` for details.

## Backend API Documentation

Base URL is configured via the `API_BASE_URL` compile-time constant in `lib/services/api_service.dart`.

### Authentication

| Token | Header | Usage |
|-------|--------|-------|
| `Password` | `Authorization` | User/admin actions |
| `AuthToken` | `Authorization` | IoT device communication |

Some endpoints also accept authentication via query parameter `auth`.

### Endpoints

#### GET /api/scale/dashboard
Get current scale status and dashboard data. Without authentication, `bank_balance` and `bank_transactions` are zeroed/empty.

#### GET /api/scale/chart
Get historical metric data for charts.
- `metric`: `"scale_beers_left"` or `"scale_active_keg"`
- `interval`: Duration (`1h`, `2d`, `3w`, `4m`, `1y`) or `"ted"` for current session

#### POST /api/scale/warehouse
Adjust warehouse inventory. Requires `Password`.
```json
{"keg": 50, "way": "up"}
```
`keg`: 10, 15, 20, 30, or 50 liters. `way`: "up" or "down".

#### POST /api/pub/active_keg
Set the currently active keg size. Requires `Password`.
```json
{"keg": 50}
```
`keg`: 0, 10, 15, 20, 30, or 50 liters (0 = none).

#### GET /api/check/password
Validate password. Returns 204 No Content if valid.

#### POST /api/ai/chat
AI chat endpoint. Requires `Password`.
```json
[{"text": "Hello", "from": "me"}, {"text": "Hi!", "from": "bot"}]
```

#### GET /api/payment/qr?auth=<Password>&amount=<amount>
Generate QR code for bank payment (PNG). Optional `amount` parameter specifies payment amount.

#### PUT /api/bank/refresh
Refresh bank data from external source. Requires `Password`. Returns 204 No Content on success.

#### GET /api/wa/qr?auth=<AuthToken>
Get WhatsApp login QR code (PNG 1024x1024).

#### GET /metrics
Prometheus metrics endpoint.

#### POST /api/scale/push
Receive weight measurements from Arduino scale. Requires `AuthToken`.
Format: `push|messageId|rssi|value`

#### PUT /api/device/rename
Rename a known BLE device. Requires `Password`. Returns 204 No Content on success.
```json
{"identity_address": "52:4B:38:1D:05:A7", "device_name": "Tomas Kozak"}
```

#### POST /api/device/presence
Announce device presence when PanBotka is detected nearby. Requires `Password`.
```json
{"device_id": "android_device_id", "rssi": -45, "nickname": "Tomas"}
```
`nickname` is optional. Returns 200 or 204 on success.
