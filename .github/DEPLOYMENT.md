# Deployment Configuration

This document describes CI/CD setup for building Android APKs and publishing Docker images via GitHub Actions.

## Workflow Triggers

### Automatic
- Push to `main` branch
- Push a tag starting with `v` (e.g., `v1.0.0`)

### Manual
1. Go to **Actions** tab in GitHub
2. Select **Test & Deploy** workflow
3. Click **Run workflow**

## Pipeline

1. **Test** - Runs `flutter analyze` and `flutter test`
2. **Build Android APK** - Builds release APK and uploads as workflow artifact
3. **Build & Push Docker** - Builds Docker image and pushes to GitHub Container Registry (GHCR)
4. **Create GitHub Release** - Attaches APK to a GitHub Release (only on `v*` tag push)

Steps 2 and 3 run in parallel after tests pass. Step 4 runs after step 2, only on tag pushes.

## Docker Image

The image is published to GHCR at:
```
ghcr.io/<owner>/<repo>/pub-dashboard
```

### Image Tags

| Trigger | Tags |
|---------|------|
| `v*` tag | `<version>`, `<major>.<minor>`, `sha-<commit>` |
| `main` push | `sha-<commit>` |

## Required Secrets

| Secret | Used by | Description |
|--------|---------|-------------|
| `API_BASE_URL` | Android APK | Backend API base URL |
| `GITHUB_TOKEN` | Docker | Built-in, no setup needed |

## Running the Docker Image

```bash
docker run -p 8080:80 -e API_BASE_URL=https://your-server.com ghcr.io/<owner>/<repo>/pub-dashboard:<tag>
```
