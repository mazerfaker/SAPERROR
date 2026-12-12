# Figma UI migration — source audit, not a release

Approved source: [SAPERROR NEW UI](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-5692).
Current successful Godot 4.8 baseline: `a0d0b60aec18bc8b18362445251a1ee2ecff2710`, [CI 48969698423](https://github.com/mazerfaker/SAPERROR/actions/runs/48969698423), private release QA asset 869896084. The 42 original Godot frames are in that ZIP. The baseline job retrieves the already-built archive and creates review-only JPEG previews. No new game build is triggered.

## Scope
55 visible UA frames; 28 hidden variants in the group “не надо” excluded as visual targets, but their existing gameplay functionality remains. 276 prototype interactions inventoried; use actual runtime rules rather than prototype-only navigation. 1426×962 native CRT raster; 1920×1080 room stays untouched.

## Initial code/design differences (not yet a rendered comparison)
- Main menu: same navigation dimensions; Figma removes visible version text and uses 27px buttons.
- Settings video: title replaces SAPERROR, back at (124,835,250,57) filled #26563F, three two-column switch rows, right language/fullscreen/resolution. Native currently uses top Back and bottom three controls.
- Difficulty: title replaces branding; left buttons y=319 and right panel y=312; native y=350.
- Classic setup: header at (88,52), size buttons (80,241), seed/timer inline at top; board (97,321,468,468); start/back at y=724.
- Classic play: timer right in title line; field (440,250,620,620); stats left (80,250); restart (80,805,300,65).
- Campaign HUD: left panel (80,71,284,820); board (515,88,786,786); hint and undo in left panel; no separate right panel. Current code uses two side panels and a smaller central grid. Preserve dynamic anomaly tools and messages, not hardcoded example stats. Pause reference has older underlying board, so preserve real current field under the overlay rather than replacing it with a fake board.
- Reward: title and health glyphs swap; button width 348 and description x=568; Next (1050,836,250,64).
- Font: Cascadia Mono Regular, 115% line height. Runtime currently prefers Consolas. Font availability and exact new author SVGs must be verified before changing assets.
- Other screens: pending detailed high-fidelity context and actual comparison; no design changes are represented as complete.

## Acceptance
No gameplay or visual code modified yet. Do not mark complete until all visible frames reviewed, exact assets acquired, Godot native controls integrated, both locales tested, actual updated captures compared to corresponding Figma frames and ZIP/Windows delivery verified. No public release, no stable branch modification. Figma asset URL retrieval failed in current execution container (DNS blocked); do not redraw or substitute.

## Stage 1 (native controls)
Baseline audit CI 48988449768 succeeded, verified source archive SHA-256, 42 PNGs and review previews. Visually inspected all 20 Ukrainian baseline previews. Implemented settings header/tabs/back and two-column video, native slider shapes, resolution title/back, difficulty geometry, protocol labels/back, safe right-side cancellation, Classic header/setup/play controls, reward geometry and pause title alignment. Existing native PixelHearts retained as Figma labels it Godot source. Figma asset downloads still blocked by container DNS, no substitute art. Cascadia Mono preferred as system font; runtime fallback remains when not installed. No claim of exact font availability or visual acceptance. Campaign HUD, narrative, lab, new artwork and other screens pending. Retain all state models and room geometry. Stage 1 test run only, not a release.

2026-12-12: Stage 1 CI 48988947077 installed Godot 4.8 and completed import; stopped at test parser line 58 because two new settings assertions were outside the tab loop. Correct indentation, preserve all assertions. Actions artifact quota also blocked upload; replace with private draft QA-only release containing 42 native screenshots and SHA256SUMS, gated on successful tests, verified privacy, target SHA and remote file metadata. No Windows game package or public release. Visual acceptance still pending. No runtime edits in this fix.
