# Aura-Code

@AGENTS.md

`AGENTS.md` comes from AntiGem. Its settings-search and emulator rules are for every agent; the part that says it is for
Gemini models is not for Claude.

Aura-Code is a fork of [AntiGem](https://github.com/antigem/antigem) (GPL-3.0): AI coding agents, a Linux terminal, an
editor and a browser on an Android phone. The app is Kotlin with Jetpack Compose (`app/`); the bridge is Go
(`agy_ide_bridge/`, `netcap/`). Android 7+ (minSdk 24). Default branch: `standalone`.

## Build and check

JDK 21, Android SDK 37, the NDK version in `gradle/libs.versions.toml`, and Go as in `agy_ide_bridge/go.mod`.

```bash
git submodule update --init --depth 1 termux-am termux-terminal-emulator   # once
bash scripts/build_all_apks.sh                       # debug APK, in output/
./gradlew :app:testDebugUnitTest
(cd agy_ide_bridge && go vet ./... && go test ./...)
python3 scripts/antigem_sync/rebrand.py check        # name, icon and update source are still Aura-Code's
```

- No Android SDK here? "Debug Build" runs on pushes to `standalone`, `fix/**` and `feature/**`.
- Don't make release builds. The sync job signs and publishes them.

## Where things are

| Area | Place in `app/src/main/java/ai/antigem/` |
|---|---|
| Agents (Claude, AGY and others) | `data/agent/` |
| Terminal and Linux environment | `data/local/` |
| Chat, editor, browser, settings screens | `ui/chat/`, `ui/ide/`, `ui/browser/`, `ui/settings/` |
| Colours and themes | `theme/` |
| App updates | `data/updater/` |

Some files are huge (`SettingsDialog.kt` has about 11,000 lines). Search, then read only the part you need.

## Staying on top of AntiGem

- The app keeps getting AntiGem's new versions, but an update must never turn it back into AntiGem. Updates are downloaded
  only from Aura-Code's own releases (`AuraCodeReleases`).
- `antigem-sync.yml` merges AntiGem every day. Keep changes small and in new files where possible, and don't reformat,
  rename or move AntiGem's code: each of those can cause a merge conflict.
- Visible text says Aura-Code. The package `ai.antigem`, saved-file markers, User-Agents and names of AntiGem's own projects
  stay. `KEEP` and `SKIP` in `scripts/antigem_sync/rebrand.py` list them.
- A new visible rebrand needs `rebrand.py` to know it, or the next sync may undo it.
- Never use GitHub's "Sync fork → Discard commits", and never change `SIGNING_PASSPHRASE` or `.github/signing/`.
- Keep the credit to AntiGem and the GPL licence.

## Rules that must not break

- Every text on screen goes in `app/src/main/assets/i18n/en.json` and is used through `L`.
  `python3 scripts/i18n/add_text.py <file.kt> "Text"` does both.
- Code must work on Android 7 and on cheap phones: watch start-up time, memory and battery.
- Never log or commit keys, tokens or chats, and open no new way in for other apps or web pages.

## Finishing a change

1. Keep existing behaviour and other people's edits. Change only what the task needs.
2. Add or update a test for logic.
3. Run the checks and report the real result. If they could not run, say so; never claim a build passed.
4. Work on a branch. Commit, push, merge or release only when asked.
