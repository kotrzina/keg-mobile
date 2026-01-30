# Deployment Configuration

This document describes CI/CD setup for deploying to app stores via GitHub Actions.

## GitHub Actions Secrets

All secrets below are required for the deployment workflow.

## Android Secrets

### `ANDROID_KEYSTORE_BASE64`

Base64-encoded Android keystore file (.jks) for signing release builds.

**How to generate:**
```bash
# Create a new keystore (if you don't have one)
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA \
  -keysize 2048 -validity 10000 -alias upload

# Encode to base64
base64 -i upload-keystore.jks | tr -d '\n'
```

Copy the output and add it as the secret value.

### `ANDROID_KEYSTORE_PASSWORD`

Password for the keystore file (the one you set when creating the keystore).

### `ANDROID_KEY_PASSWORD`

Password for the signing key within the keystore (often the same as keystore password).

### `ANDROID_KEY_ALIAS`

Alias of the key in the keystore (e.g., `upload`).

### `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`

JSON content of the Google Play service account for automated uploads.

**How to obtain:**
1. Go to [Google Play Console](https://play.google.com/console)
2. Navigate to **Settings** → **API access**
3. Click **Create new service account**
4. In Google Cloud Console, create a service account with a JSON key
5. Back in Play Console, grant the service account **Release manager** permissions
6. Copy the entire JSON file content as the secret value

---

## macOS Secrets

### `MACOS_CERTIFICATE_BASE64`

Base64-encoded Developer ID Application certificate (.p12) for code signing.

**How to export:**
1. Open **Keychain Access** on your Mac
2. Find your "Developer ID Application" certificate
3. Right-click → Export → Save as .p12 with a password
4. Encode:
   ```bash
   base64 -i certificate.p12 | tr -d '\n'
   ```

### `MACOS_CERTIFICATE_PASSWORD`

Password used when exporting the .p12 certificate.

### `MACOS_INSTALLER_CERTIFICATE_BASE64`

Base64-encoded "3rd Party Mac Developer Installer" certificate (.p12) for creating signed packages.

**How to export:** Same process as above, but for the installer certificate.

### `MACOS_INSTALLER_CERTIFICATE_PASSWORD`

Password for the installer certificate .p12 file.

### `KEYCHAIN_PASSWORD`

A randomly generated password for the temporary keychain created during CI builds.

**How to generate:**
```bash
openssl rand -base64 32
```

### `APPLE_TEAM_ID`

Your Apple Developer Team ID.

**How to find:**
1. Go to [Apple Developer Account](https://developer.apple.com/account)
2. Navigate to **Membership Details**
3. Copy the **Team ID** (10-character string like `ABCD1234EF`)

### `APPLE_DEVELOPER_NAME`

Your name or organization name as it appears on your Apple certificates.

Example: `John Doe` or `Acme Corp`

### `APPLE_ID`

Your Apple ID email address used for App Store Connect.

### `APPLE_APP_SPECIFIC_PASSWORD`

App-specific password for authenticating with Apple services from CI.

**How to generate:**
1. Go to [appleid.apple.com](https://appleid.apple.com)
2. Sign in → **App-Specific Passwords**
3. Click **Generate an app-specific password**
4. Name it (e.g., "GitHub Actions")
5. Copy the generated password

---

## Adding Secrets to GitHub

1. Go to your repository on GitHub
2. Navigate to **Settings** → **Secrets and variables** → **Actions**
3. Click **New repository secret**
4. Add each secret with its name and value

### Required Secrets Checklist

**Android (5 secrets):**
- [ ] `ANDROID_KEYSTORE_BASE64`
- [ ] `ANDROID_KEYSTORE_PASSWORD`
- [ ] `ANDROID_KEY_PASSWORD`
- [ ] `ANDROID_KEY_ALIAS`
- [ ] `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`

**macOS (8 secrets):**
- [ ] `MACOS_CERTIFICATE_BASE64`
- [ ] `MACOS_CERTIFICATE_PASSWORD`
- [ ] `MACOS_INSTALLER_CERTIFICATE_BASE64`
- [ ] `MACOS_INSTALLER_CERTIFICATE_PASSWORD`
- [ ] `KEYCHAIN_PASSWORD`
- [ ] `APPLE_TEAM_ID`
- [ ] `APPLE_DEVELOPER_NAME`
- [ ] `APPLE_ID`
- [ ] `APPLE_APP_SPECIFIC_PASSWORD`

---

## Triggering Deployments

### Via Git Tag
Push a tag starting with `v` to trigger deployment:
```bash
git tag v1.0.0
git push origin v1.0.0
```

### Manual Trigger
1. Go to **Actions** tab in GitHub
2. Select **Deploy to Stores** workflow
3. Click **Run workflow**
4. Choose platform: `all`, `android`, or `macos`

---

## Deployment Tracks

| Platform | Track | Description |
|----------|-------|-------------|
| Android | `internal` | Internal testing track (change in workflow to `alpha`, `beta`, or `production`) |
| macOS | App Store Connect | Uploaded for TestFlight/App Store review |

To change the Android track, edit `.github/workflows/deploy.yml` line with `track: internal`.
