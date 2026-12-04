# Releasing and the checklist for a real machine

## Everyday changes
1. `git pull`
2. Make the change, then run `scripts/check.sh`.
3. `git add -A`, then `git status` and read the list.
4. `git commit -m "What changed"`
5. `git push origin main`
6. On GitHub → Actions, wait for `ci` to pass.

## Dry run (builds and tests installers, releases nothing)
GitHub → Actions → release → Run workflow. Download the installers from the run's Artifacts.

## Release
1. Set `version:` in `pubspec.yaml` and `appVersion` in `lib/domain/study/study.dart` (a test keeps them equal).
2. Date the entry in `CHANGELOG.md`, update the Download section of `README.md`, commit and push.
   Then `git tag v0.1.0 && git push origin v0.1.0`.
3. The workflow makes a **draft** release with the installers and `SHA256SUMS`. Read it, then press Publish.

## What CI checks, and what it does not
CI installs each package and checks the app is still running after 10 seconds. It does not click anything or
look at the window.

## Checklist for each machine
- [ ] Install by following `docs/INSTALL.md`; note any wording that does not match.
- [ ] Icon and name "ImmunoAtlas" look right in the dock or taskbar and app list.
- [ ] Window opens, resizes, will not shrink below the minimum, and reopens where you left it.
- [ ] With the network off: search, one diagram, one walkthrough, one flashcard, one quiz.
- [ ] Save a PNG, a PDF and a CSV, and open each.
- [ ] A source link opens in your browser.
- [ ] Dark mode and progress are still there after quitting.
- [ ] Uninstall works.
