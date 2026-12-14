# New UI fidelity pass

Source of truth: the owner's original UA.zip PNGs (2139×1443), at 1.5× the 1426×962 native CRT. Figma's layer API is unavailable due to its plan rate limit. PNGs are reference material only; the live UI remains native Godot controls, not flattened screenshots.

Verified from the raster: main sidebar (42,88,405,742), field (515,88,786,786), progress bar (65,442,362,18), primary actions (58,527,370,62) and (58,611,370,62); common body text ink indicates a 22px Public Pixel size, boot caption 27px, DotGothic title 72px. Menu and settings are calibrated accordingly. Mode selection follows the reference button positions (124,324,1170,96), (124,436,1170,96), (124,548,1170,96), (124,660,1170,96).

Actual runtime captures are exported from the native CRT before curvature and room composition. The private UI_QA ZIP includes reference-comparison/ with side-by-side reference vs runtime images, pixel differences and a CSV. Dynamic game values and animations can differ, so pixel differences are review evidence rather than a false automatic declaration of 1:1 parity. Not all original PNG states have a matching capture yet. Existing test coverage is not proof of complete visual fidelity.

Editor source ZIP includes generated, verified original fonts, SVGs, frames and SFX. Main menu and game layout previews use native editable nodes, including sample cell controls and supplied SVGs. Video, audio and accessibility settings now include the title, tabs and controls in one scene. Other template scenes remain editable; further visual review is required for all screen variants.
