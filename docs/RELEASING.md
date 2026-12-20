# Releasing INR Saathi

GitHub Actions tests every change and uploads builds to Google Play.
Today Play Console has only **Internal testing** and **Closed testing**, so releases go
to Closed testing. The version stays `0.y.z` until we choose to go to 1.0.

## How it works

| Event | Workflow | Result |
|---|---|---|
| Open or update a pull request | `CI` (`.github/workflows/ci.yml`) | Format check, `flutter analyze`, `flutter test`, release build. **Nothing is uploaded.** |
| Push or merge to `main` | `Release` (`.github/workflows/release.yml`) | Tests, then a signed bundle goes to **Internal testing**. Release-please updates its release PR. |
| Merge the "chore(main): release 0.x.y" PR | `Release` | Tag `v0.x.y`, GitHub release with the changelog and a signed `inr-saathi.apk` attached (the fixed name keeps README's "Download the latest APK" link working), signed bundle goes to **Closed testing** (`alpha`). |

A release run uploads only to Closed testing, not to Internal as well. Internal testers
still get it, because Play serves the highest available version.

## Versions

- **Version name** (`0.Y.Z`, what users see) lives in `pubspec.yaml`. Release-please
  bumps it from commit messages:
  - `fix: …` → patch (0.2.0 → 0.2.1)
  - `feat: …` → minor (0.2.1 → 0.3.0)
  - `feat!: …` / `BREAKING CHANGE` → still only minor (`bump-minor-pre-major`), so the major stays 0
  - `chore:`, `refactor:`, `docs:` → no bump, hidden from the changelog
  - Going to 1.0 is deliberate: a commit with the footer `Release-As: 1.0.0`
- **Version code** (Play's internal number) is set by CI to
  `VERSION_CODE_OFFSET + run number`. **Don't bump the `+N` in `pubspec.yaml` by hand.**

Settings: `release-please-config.json` and `.release-please-manifest.json` (the current version).

## One-time setup

### 1. Google Play service account

1. [Google Cloud Console](https://console.cloud.google.com/): create or pick a project,
   then enable the **Google Play Android Developer API**.
2. IAM & Admin → Service accounts → **Create service account** → open it →
   Keys → **Add key → JSON**, and download the file.
3. Play Console → **Users and permissions** → **Invite new users** → paste the service
   account's email → give it access to INR Saathi with permission to **release to
   testing tracks**.

### 2. GitHub secrets and variables

GitHub → **s2sharpit/inr-saathi → Settings → Secrets and variables → Actions**.

Secrets:

| Name | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | The upload keystore as base64. Windows (PowerShell): `[Convert]::ToBase64String([IO.File]::ReadAllBytes('C:\Users\s2sharpit\keystores\inr-saathi-upload.jks')) \| Set-Clipboard`, then paste. macOS/Linux: `base64 -w0 inr-saathi-upload.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | `storePassword` from `android/key.properties` |
| `ANDROID_KEY_PASSWORD` | `keyPassword` from `android/key.properties` |
| `ANDROID_KEY_ALIAS` | `upload` |
| `PLAY_SERVICE_ACCOUNT_JSON` | The whole JSON key file from step 1 |

Variables:

| Name | Required | Value |
|---|---|---|
| `VERSION_CODE_OFFSET` | no | Above any version code ever uploaded by hand. Default `100`. Put it on the **Variables** tab (a secret with the same name also works) |
| `PLAY_RELEASE_TRACK` | no | Track for releases. Default `alpha` (Closed testing); later `production` |
| `PLAY_RELEASE_STATUS` | no | Default `completed`; `draft` if Play rejects uploads (see Troubleshooting) |

### 3. Let release-please open pull requests

GitHub → **Settings → Actions → General → Workflow permissions** → tick
**Allow GitHub Actions to create and approve pull requests** → **Save**.
Leave the default token on "Read repository contents"; the workflow asks for write
access per job.

## Releasing to Closed testing

1. Merge your work into `main` through pull requests, using conventional commit messages.
   Each merge lands on Internal testing. Try it there.
2. Open the **"chore(main): release 0.x.y"** pull request that release-please keeps
   up to date. Check the version and `CHANGELOG.md`, and edit the notes if you like;
   they become the GitHub release notes.
3. **Merge it.** The Release run tags `v0.x.y`, creates the GitHub release and uploads
   to Closed testing.
4. Check Play Console → **Testing → Closed testing → Alpha** for version `0.x.y` with
   version code `VERSION_CODE_OFFSET + run number`.

## Run the upload by hand (retry a failed release)

GitHub → **Actions → Release → Run workflow** → pick the track (`alpha` = Closed testing,
`internal`) → **Run workflow**. It builds the current `main` with a new version code
and uploads it. Use it when a release's upload failed: re-running the old run uses
that commit's files, so a fix pushed since won't apply.

## Manual upload (fallback)

To upload by hand from this machine, which needs `android/key.properties`:

```sh
flutter build appbundle --release --build-number=<next unused code>
```

The bundle is at `build/app/outputs/bundle/release/app-release.aab`. Keep manual codes
below `VERSION_CODE_OFFSET` so they never collide with CI's.

## Troubleshooting

| Error | Cause and fix |
|---|---|
| `release-please failed: GitHub Actions is not permitted to create or approve pull requests` | Setup step 3 isn't done. Tick the setting, then in the failed run click **Re-run failed jobs**. Release-please reuses its pushed branch and opens the PR, then deploy runs. Re-running is safe: the failed run never uploaded. |
| `Version code N has already been used` | The code was taken by an earlier upload. In CI, raise `VERSION_CODE_OFFSET` above the highest code in Play Console and re-run. By hand, build with a higher `--build-number`. Re-running a *successful* run always hits this, so re-run only failed uploads. |
| `VERSION_CODE_OFFSET must be a whole number` | The variable or secret holds something other than digits (a space, quotes). Fix the value. If it is unset, CI uses `100`. |
| Upload fails because the app is a draft or was never published | Set `PLAY_RELEASE_STATUS=draft`, re-run the failed job, then roll out the draft release from Play Console. |
| `The caller does not have permission` / 403 from Play | The service account isn't invited in Play Console, lacks release permission for this app, or the API isn't enabled (setup step 1). Invites can take a few minutes to apply. |
| `base64: error: invalid input` | The secret isn't clean base64 (certutil BEGIN/END lines, line breaks, extra text). Re-create it in PowerShell: `[Convert]::ToBase64String([IO.File]::ReadAllBytes('C:\path\to\upload.jks')) \| Set-Clipboard`, then paste it as the secret. |
| `doesn't decode to a keystore that opens` | The keystore secret is wrong or truncated, or `ANDROID_KEYSTORE_PASSWORD` doesn't match it. |
| Bundle signed with the wrong key / upload certificate mismatch | `ANDROID_KEYSTORE_BASE64` isn't the upload keystore, or the alias or passwords are wrong. Re-encode the `.jks` with `base64 -w0`. |
| `CI` fails at `dart format` | Run `dart format lib test` locally and commit. |
| Release-please PR shows no checks | Expected: PRs created by `GITHUB_TOKEN` don't trigger other workflows. It only changes the version and changelog. |

## Moving to Production later

Once Play grants Production access (new personal accounts first need a closed test
with 12+ testers for 14 days), set `PLAY_RELEASE_TRACK=production`. No workflow
change is needed.
