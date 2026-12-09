# SAPERROR — 1.1.0 (Live Environment V2.5 candidate)
The numbers don't lie. Usually. / Числа не брешуть. Зазвичай.

Offline Windows x64 analog-horror minesweeper roguelite. Godot 4.7.2 stable. This is a private-use V2.5 integration candidate based on verified 1.0.1. The native terminal starts powered off; click the physical round power button. The first-launch safety notice is retained before BIOS. All gameplay and existing settings remain. It is not a public release or a manually accepted hardware build. Do not redistribute packages or source assets without rights clearance.

## Play
Extract the whole Windows x64 ZIP into one folder and run SAPERROR.exe. Keep SAPERROR.pck next to it. No Godot installation needed. Campaign: four acts, ten sectors, four difficulties and three endings. Anomaly Lab and Classic are separate modes; finite Free Run unlocks after an ending. Endless mode is also available. Settings include Ukrainian/English, audio mixer, CRT and accessibility. Local save is in Godot user:// (normally %APPDATA%/Godot/app_userdata/SAPERROR/ on Windows); back up the session files before upgrading. Optional session analytics are off by default; opt in or revoke in Settings > Privacy. The installer also offers an unchecked opt-in. No internet connection is required for play. See [PRIVACY.md](PRIVACY.md).

Controls: left click reveal, right click or physical F flag, middle click or Space on open cell chord, arrows move focus, Tab changes control, Enter/Space activates, Escape goes back, F11 toggles fullscreen when CRT has focus. Horror, sudden audio and flashing light: adjust audio and accessibility options. The first-launch warning offers a reduced-effects and mute preset; room lamp flicker can be switched off separately.

## Source
Open project.godot with Godot 4.7.2 stable, import and press F5. Matching export templates required for a Windows build. Original 1.0.1 artwork is preserved in Git history. V2.5 uses the exact supplied PNG/WAV composition, not the old room or HTML runtime. The approved game and installer icons remain unchanged. [GDD](docs/SAPERROR_GDD.md) | [Roadmap](docs/ROADMAP.md) | [Final beta QA](docs/FINAL_BETA_QA.md).

## CI
Development branch visual-foundation. Download packages only from a successful workflow. Source ZIP and cumulative binary patch against the baseline named in patch-base.txt are separate from the portable game. Native smoke gates, certified boards, regression suites, ZIP entries and asset hashes are checked. Hardware acceptance and rights clearance remain open before public distribution. At the owner's request, final CI archives may be uploaded before the repository becomes private; retention is one day. Public repository artifacts may be accessible to other GitHub users. Image-bearing QA artifact uploads remain private-only. See [release notes](docs/RELEASE_NOTES_100.md) and [hotfix notes](docs/RELEASE_NOTES_101.md).

## License
Project rights retained. See LICENSES.md. Third-party audio provenance/redistribution clearance must be completed before public release.

### Private build downloads (1.1.0)
Verified Windows ZIP, Setup, Source, Patch and SHA256SUMS are delivered via an unpublished draft GitHub Release in the private repository, instead of Actions Artifacts. Delivery is gated on all mandatory tests and remote asset verification. Do not publish the draft or make the repository public. No redistribution clearance is implied.
