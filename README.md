# INR Saathi

Track INR readings and warfarin doses. Flutter app, Android first.

## Releasing

Pull requests run tests only. Every merge to `main` goes to Play **Internal testing**.
Merging the release-please "chore(main): release 0.x.y" PR goes to **Closed testing**.
Version codes are set by CI; don't bump `+N` in `pubspec.yaml`.

Setup, the release steps and troubleshooting: **[docs/RELEASING.md](docs/RELEASING.md)**.
