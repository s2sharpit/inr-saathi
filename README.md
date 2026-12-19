# INR Saathi

Track INR readings and warfarin doses. Flutter app, Android first.

## Releasing

GitHub Actions builds and ships the app:

| Event | What happens |
|---|---|
| Pull request | `CI`: format check, `flutter analyze`, `flutter test`, release build. Nothing is uploaded. |
| Push / merge to `main` | `Release`: tests, then upload to Play **Internal testing**. |
| Merge the release-please PR | `Release`: tags `vX.Y.Z`, creates a GitHub release, uploads to **Closed testing**. |

### Versions

- **Version name** (`0.Y.Z`, shown to users) lives in `pubspec.yaml` and is bumped by
  [release-please](https://github.com/googleapis/release-please) from commit messages:
  `fix:` → patch, `feat:` → minor. The major stays `0` (even `feat!:` only bumps the
  minor) until a commit carries the footer `Release-As: 1.0.0`.
  Release-please keeps an open "chore(main): release …" PR with the bump and
  `CHANGELOG.md`; merge it when you want a release.
- **Version code** is set by CI: `VERSION_CODE_OFFSET + run number`. Don't bump the
  `+N` in `pubspec.yaml` by hand.

Use [conventional commits](https://www.conventionalcommits.org/) (`feat: …`, `fix: …`,
`chore: …`) so versions and the changelog come out right.

### One-time setup

**1. Google Play service account**

1. Google Cloud Console → create or pick a project → enable the
   **Google Play Android Developer API**.
2. IAM → Service accounts → create one → Keys → add a JSON key and download it.
3. Play Console → Users and permissions → invite the service account's email →
   give it access to INR Saathi with permission to release to testing tracks.

**2. GitHub → Settings → Secrets and variables → Actions**

Secrets:

| Name | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | The upload keystore, base64-encoded (`base64 -w0 inr-saathi-upload.jks`) |
| `ANDROID_KEYSTORE_PASSWORD` | `storePassword` from `android/key.properties` |
| `ANDROID_KEY_PASSWORD` | `keyPassword` from `android/key.properties` |
| `ANDROID_KEY_ALIAS` | `upload` |
| `PLAY_SERVICE_ACCOUNT_JSON` | The whole JSON key file from step 1 |

Variables:

| Name | Value |
|---|---|
| `VERSION_CODE_OFFSET` | A number above the highest version code already in Play Console, e.g. `100` |
| `PLAY_RELEASE_TRACK` | Optional. Track for releases; default `alpha` (Closed testing). Later `production`. |
| `PLAY_RELEASE_STATUS` | Optional. Default `completed`; use `draft` if Play rejects uploads because the app was never published. |

**3. Allow release-please to open PRs**

GitHub → Settings → Actions → General → Workflow permissions → tick
**Allow GitHub Actions to create and approve pull requests**.

### Notes

- Re-running a *successful* Release run reuses its version code and Play rejects it;
  re-run only failed uploads.
- Release-please PRs don't trigger `CI` (GitHub doesn't run workflows for PRs made by
  `GITHUB_TOKEN`); they only change the version and changelog.
