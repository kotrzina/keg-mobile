# Contributing to Keg Scale Mobile

Thank you for your interest in contributing to Keg Scale Mobile!

## Development Setup

1. **Prerequisites**
   - Flutter SDK (3.10.7 or later)
   - Xcode (for macOS/iOS builds)
   - Android Studio (for Android builds)

2. **Clone and install dependencies**
   ```bash
   git clone <repository-url>
   cd keg_scale_mobile
   flutter pub get
   ```

3. **Configure the API URL**

   The app requires a compatible backend API. Set the `API_BASE_URL` at build time:
   ```bash
   flutter run -d macos --dart-define=API_BASE_URL=https://your-server.com
   flutter run -d android --dart-define=API_BASE_URL=https://your-server.com
   ```

4. **Run static analysis and tests**
   ```bash
   flutter analyze
   flutter test
   ```

## Code Style

- Follow the Flutter/Dart style guide
- Run `flutter analyze` before submitting changes
- Keep commits focused and write clear commit messages

## Pull Requests

1. Fork the repository
2. Create a feature branch from `main`
3. Make your changes
4. Ensure `flutter analyze` passes with no issues
5. Ensure `flutter test` passes
6. Submit a pull request with a clear description of the changes

## Deployment

For information on setting up CI/CD deployment to app stores, see [.github/DEPLOYMENT.md](.github/DEPLOYMENT.md).
