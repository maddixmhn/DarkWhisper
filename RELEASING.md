# Releasing DarkWhisper

1. Run `scripts/ci/set_version.sh vX.Y.Z` and write `docs/release-notes/vX.Y.Z.md`.
2. Open a pull request to `develop`. CI builds the image for amd64 and arm64 and installs it with `deployment/install.sh`.
3. Merge it. The `release` workflow repeats that test, pushes `ghcr.io/maddixmhn/darkwhisper:X.Y.Z` and `:latest`, and makes the GitHub release.

## Version single source of truth

- Backend reads `Chatwoot.config[:version]` from `config/app.yml`.
- Frontend/package identity lives in `package.json`.
- Both are written together by `scripts/ci/set_version.sh` inside the release
  commit — never bump them manually.
