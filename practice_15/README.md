# Practice 15 — Interview Day

No new Flutter this week: how my GitHub, my CV and my answers look from the outside.

| File | What is in it |
|---|---|
| [NOTES.md](NOTES.md) | the ninety-second notes, CV feedback, warm-up timings |
| [INTERVIEW.md](INTERVIEW.md) | twenty answers in three sentences (each names a file in Wishly), three stories, recording notes |
| [docs/cv.md](docs/cv.md) | one-page CV source → export to `docs/cv.pdf` |
| [warmups/](warmups/) | three live-coding warm-ups, warm-up 2 done twice |
| [../Wishly_lab02/README.md](../Wishly_lab02/README.md) | Lab 2 README rewritten from the starter skeleton |

## Running a warm-up

The warm-ups contain only `lib/`, `test/` and `pubspec.yaml`. Tests run as is; to run on the emulator, add the platform folders once:

```bash
cd warmups/warmup_2_list
flutter create --platforms=android,ios .   # keeps lib/ and test/, adds android/ ios/
flutter pub get
flutter test
flutter run
```

## Level 1 checklist: GitHub in the order a reviewer sees it

**Profile** (github.com/settings/profile)
- [ ] real name, a photo, bio: `Flutter developer · KBTU · 2026`
- [ ] pinned: the Lab 2 repository + `flutter-2026-Daryn` (or practice 14)

**Lab 2 repository.** Wishly lives in a folder of this monorepo, so it gets its own repository with the folder's history:

```bash
# in flutter-2026-Daryn, after committing everything
git subtree split --prefix=Wishly_lab02 -b wishly
# create an EMPTY public repo "wishly" on github.com (no README), then:
git push https://github.com/ydaryn/wishly.git wishly:main

gh repo edit ydaryn/wishly \
  --description "Flutter shopping planner: REST catalogue + CRUD wishlist, provider, offline cache, 51 tests" \
  --add-topic flutter --add-topic dart --add-topic provider
```

- [ ] two screenshots in `Wishly_lab02/docs/`: `list.png` (catalogue) and `offline.png` (error/offline state: emulator in airplane mode, or `USE_FAKES` + "fail")
- [ ] `features/`, `core/`, `test/` visible at the top; no `build/`, no `key.properties`, no `.jks` (checked, see NOTES.md)

**Release** (with the arm64 APK from the Lab 2 build):

```bash
cd Wishly_lab02
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=build/symbols/1.0.1+2 --dart-define-from-file=env/prod.json
gh release create v1.0.1 build/app/outputs/flutter-apk/app-arm64-v8a-release.apk \
  -R ydaryn/wishly --title "Wishly 1.0.1+2" --notes-file CHANGELOG.md
```

**The test:** open the profile in a private window, timer for 90 seconds → NOTES.md.
