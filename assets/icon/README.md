# Official SAPERROR icon

The master `saperror.svg` is the supplied pixel-art design, cropped from its original 54×54 canvas to the occupied 19×19 pixel square without altering any source color.

- `saperror.png`: 1254×1254 RGBA, integer-scaled with nearest-neighbor sampling. SHA256: `9b5ea331193959b548fd9582efbf953b6046b14a75d7e1089d5195f39dd870ba`.
- `SAPERROR.ico`: 16, 24, 32, 48, 64, 128 and 256 pixel RGBA frames, scaled directly from the cropped design without smoothing. SHA256: `06edac2f61f1619767c96adf48a20263aeaf2d9460023e1090f89e294b1d9e28`.

CI requires both approved raster files and verifies the exported executable icon. The native window/taskbar setting is configured in project.godot. On Windows the actual taskbar/shortcut appearance must still be checked manually.
