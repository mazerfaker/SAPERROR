# SAPERROR Release Candidate — 0.9.0-rc.1
Verified beta baseline: 6826dcd / CI 46047792977 (30 suites, 686123 assertions, zero failures). RC.1 freezes gameplay features; only release blockers, accessibility completion, QA and packaging changes. No main merge or public release.
## RC.1
- Localized first-launch warning before screen effects and boot audio; normal or reduced effects + mute. Persist acknowledgement and independent lamp toggle. Default lamp cadence and exact approved assets remain unchanged for normal play.
- Engine LICENSE.txt and COPYRIGHT.txt from the pinned upstream tag, bundled with portable game. Correct license inventory; external audio provenance is still a blocker, not cleared by filename.
- New isolated warning/setting and lamp tests; full prior regression and native smoke gates retained. CI pending.
## RC.2 (proposed)
- Manual Windows acceptance and fixes: clean install/upgrade, fullscreen/windowed, physical displays, audio listening, actual hardware performance, novice and experienced players, all difficulty profiles, screenshots, both locales.
- Review remaining GDD gaps, especially text scale and first-run flow. No unapproved mechanic expansion.
## RC.3 (proposed)
- Portable Windows build only; no telemetry or collection. Audit asset license evidence and Steam package/capsules; release notes and checksums.
## Release gate
No 1.0 until confirmed manual acceptance, unresolved critical/high issues closed, audio redistribution rights documented, verified Windows/source/patch, and explicit approval. Existing GitHub runner Node 20 warning is noncritical. Native smoke is not a real 72-hour hardware run.

## RC.8 — Final Release Validation
Baseline RC.7 commit 64abdbfc6ccb1e59deb9fb2f71f4b05cc2aca9ca. Analytics unit, isolated D1 integration, production read-only smoke and Windows package workflows passed. RC.8 adds automated privacy settings/restart and simulated transport failure checks; pending CI. Existing production analytics uses explicit v4 consent and schema 2. No synthetic production session is inserted.

### Manual release acceptance (not yet confirmed)
- [ ] Install the new Retro98 package on a real Windows PC; default unchecked; launch and play without internet, then test the portable package.
- [ ] Verify new saved runs receive different seeds and loading an existing save retains its seed.
- [ ] Verify portable Windows ZIP launches offline without any telemetry settings or client.
- [ ] Restart after withdrawal, confirm Off; opt in again and verify a fresh session. Disconnect internet while opted in and ensure gameplay continues.
- [ ] Review clean install/upgrade/uninstall, both locales, accessibility and physical display/audio performance.
- [ ] Obtain documented redistribution rights for all external audio identified in LICENSES.md, including the ballast recording; review source-package rights.
- [ ] Obtain explicit public release approval. CI is not manual acceptance. No public release or main merge in RC.8.

## RC.9 — automated native release validation
RC8 c4194f5: Windows run 46152288064, analytics run 46152288079; passed. Server commit b011257: D1 run 46152115391, deploy run 46152115476; passed. Installer handoff allow and deny passed. Owner opted to skip their own manual test; record this as not performed, not as passed. RC9 adds a required native game-window active clock and offline gameplay check (20 seconds real elapsed, menu exclusion, resume, revoke; transport removed before consent; no production writes). Full physical hardware and actual end-to-end real-client delivery remain unverified. Private candidate only; no public release until remaining redistribution and release authorization gates are resolved.

## 1.0.0 — private-use preparation (owner approved)
RC9 commit e30cbfa passed Windows CI 46153280062 and Analytics QA 46153280076 including mandatory native analytics clock/offline gate and installer allow/deny handoff. The owner approved proceeding to the private-use 1.0.0 build, without personal manual testing. This does not waive public redistribution rights or constitute hardware acceptance. Version and packaging only; no gameplay or approved assets altered. All final archives and SHA256 manifest required. CI pending. The repository was public at preparation time; final archive and image-bearing QA artifact uploads are gated on private repository visibility. No public release, tag or main merge.

## 1.0.1 stability hotfix
Based on 1.0.0 preparation c2fd175 (its Windows CI was still running when development began). RC9 is the last confirmed full Windows baseline at that point. Add RAM-only bounded final summary buffering and native close save. Final release CI pending, no claim of real production delivery. Owner explicitly requested downloading final CI archives before changing repository visibility because of private Actions limits. Enable short-lived CI package upload (one day), no public GitHub Release or tag. Other signed-in GitHub users may access artifacts while repository is public. QA log uploads remain private-only. Rights clearance and manual acceptance remain unconfirmed.

## 1.1.0 Live Environment V2.5
Original 1.0.1 retained on visual-foundation. Separate staging branch. New PNG/WAV source bytes and browser reference frames must pass pinned manifest; no old-background fallback. Cold physical start and existing first-run safety notice, then original BIOS; existing shutdown still exits. QA pending. No new public release or main merge.

2026-12-09: V2.5 initial Windows CI 48388493888 passed approved hashes, Godot import and LIVE_QA 155593 checks (24h at 100x). LONG_RUN_QA 467472 checks / 5 failures, all exact equality of fractional CRT coordinates at checkpoints; 60 sectors completed, no orphans. Align assertion tolerance to existing 0.01px test without changing geometry. GitHub artifact storage quota blocked QA upload. Native render/audio and packaging not reached. Retry held until storage available.

Artifact cleanup run 48389911482 completed successfully: 195 obsolete November artifacts removed, 2 RC9 backup artifacts retained (157.1 MiB). Repository remains private. Trigger one combined Windows validation of the CRT tolerance correction; account-level quota recalculation is not confirmed. No new gameplay or art changes.

2026-12-09: CI 48392147192 passed all mandatory validation, Windows export, Retro98 installer and four archive checksums. LIVE_QA 155593/155593; LONG_RUN_QA 467472/467472; FINAL_POLISH_QA 12870/12870. Both artifact uploads rejected by account quota even after cleanup. Owner requested working archive delivery. Replace Actions artifact uploads on this branch with a private draft GitHub Release, unique run/attempt identifier, verified source SHA, five checked assets and no publish operation. Repository privacy checked before delivery; no existing release or artifact deleted. One full CI rerun required because previous runner discarded its local outputs. Manual acceptance still open.

## 1.2.0 Gameplay & UI Refinement
Verified baseline: 1.1.0 9ff4faf / CI 48400575025; five draft release assets verified. New ui-refinement branch retains that stable build. All twelve owner UI changes implemented; no approved V2.5 artwork, audio or CRT shader/geometry changed. One consolidated Windows run required. Headless regression includes all settings tabs, both locales, four text scales, Classic setup/play for all sizes, pause/return and reward skip persistence; native test saves 42 screenshots (both locales at 1920x1080 plus 1280x720 and 2560x1440) and exercises native ESC and pointer blocking. Screenshots still require visual review; physical hardware and real production telemetry not manually accepted. Boss encounter exit/resume preserves model in the running process, not a new disk serialization of active boss boards. Existing intentional Konami completion remains input-locked during its short animation. No public release.

2026-12-10: Windows CI 48565612005 (3475835) verified original PNG, icons, all V2.5 assets and import. New UI headless suite reported 23059 checks, zero assertion failures, but strict Godot log gate rejected TextServerAdvanced `_shape_run` `Parameter fd is null` at ui_refinement_test.gd:46 (theme replacement). Keep a stable SystemFont resource for the terminal lifetime, with unchanged family list and fallback order, and assert resource identity across all scale/locale cycles. This is a targeted hypothesis, not a confirmed engine fix. Strict ERROR detection unchanged. Native screenshots, remaining tests and packaging were not reached. Retry one comprehensive CI run.

2026-12-10: CI 48566950493 (9dfe3ff) passed strict headless imports and UI_REFinement 23067 checks / 0 failures, UI_RENDER 93 checks / 42 screenshots / 0 failures, LONG_RUN 467472 / 0, FINAL_POLISH 12870 / 0, CRT and analytics gates, and exported Windows smoke/icon. Native soak was UNCONFIRMED despite the workflow step reporting success: 542 checks, one failure, hum wraps=1 and music wraps=1 at 72s; runner about 18 FPS. Packaging correctly refused this status. Extend native soak to 120 real seconds (with larger timeouts) retaining minimum one actual hum wrap and two actual music wraps, continuous playback, unchanged player/resource identity and all existing packaging gates. No game code/audio changes and no suppression of failures. WASAPI output initialization warnings on hosted runner mean physical sound output is not confirmed. No new release assets until all gates pass.

## Technical revision (1.2.0)
Installer and analytics client/backend sources and related workflows removed from this branch. Existing save format and approved game assets retained. New runs receive a random initial seed before saving. Historical records above refer to earlier builds, not current requirements. Existing deployed Cloudflare services and historical data are outside this repository change. CI pending.
