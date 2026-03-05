# Deployment Configuration

This document describes CI/CD setup for building and publishing Docker images via GitHub Actions.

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
2. **Build & Push Docker** - Builds Docker image and pushes to GitHub Container Registry (GHCR)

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

## Authentication

No additional secrets are required. The workflow uses the built-in `GITHUB_TOKEN` for GHCR authentication.

## Running the Docker Image

```bash
docker run -p 8080:80 -e API_BASE_URL=https://your-server.com ghcr.io/<owner>/<repo>/pub-dashboard:<tag>
```
