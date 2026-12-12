# Stage 5 — exact asset export handoff (blocked on bytes)

Stage 4 verified at `ae8f2a35920fdcc47c5391431135f1ed46729db6`: [CI](https://github.com/mazerfaker/SAPERROR/actions/runs/48994178131), 126 native screenshots. Stage 5 is not a pass. Figma design context and layer metadata are accessible; direct authorized SVG export URLs returned, but curl fails with DNS resolution for www.figma.com in the execution environment. Neither the old SVGs nor screenshots are approved substitutes.

## Export checklist
Use the links below to select the **individual artwork layer** in the approved Figma page. Export SVG at original size; do not export the enclosing screen. Save with the indicated filename, put all files in one ZIP. New groups are first priority. Keep separate nodes for variants; deduplicate only after comparing bytes and rendered appearance.

| File | Figma node | Slot (x, y, w, h) | Classification |
|---|---|---|---|
| `boss_admin.svg` | [89:4130](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=89-4130) | 1237, 40, 108.67, 97.44 | new |
| `boss_admin_liar.svg` | [89:4144](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=89-4144) | 1237, 40, 108.67, 97.44 | new |
| `boss_admin_loop.svg` | [89:4158](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=89-4158) | 1237, 40, 108.67, 97.44 | new |
| `boss_loop.svg` | [89:4206](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=89-4206) | 1266, 52, 80.46, 88.77 | new |
| `boss_liar.svg` | [89:4172](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=89-4172) | 1263, 44, 79.21, 88 | new |
| `boss_watcher.svg` | [89:4109](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=89-4109) | 1239.06, 51.06, 91.94, 91.95 | new |
| `act_admin.svg` | [89:4218](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=89-4218) | 952.66, 317, 317.36, 284.56 | new |
| `act_boot.svg` | [63:7117](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-7117) | 850, 353, 470, 372 | original-labelled |
| `act_corruption.svg` | [63:7163](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-7163) | 850, 353, 470, 372 | original-labelled |
| `boss_double_lab.svg` | [63:7508](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-7508) | 658, 44, 110, 88 | original-labelled |
| `boss_watcher_lab.svg` | [63:7570](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-7570) | 658, 44, 110, 88 | original-labelled |
| `boss_liar_lab.svg` | [63:7642](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-7642) | 658, 44, 110, 88 | original-labelled |
| `boss_mimic_lab.svg` | [63:7724](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-7724) | 1236, 52, 110, 88 | original-labelled |
| `boss_null_lab.svg` | [63:7789](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-7789) | 1236, 44, 110, 88 | original-labelled |
| `boss_instability_lab.svg` | [63:7861](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-7861) | 1236, 44, 110, 88 | original-labelled |
| `boss_magnet_lab.svg` | [63:7919](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-7919) | 1236, 44, 110, 88 | original-labelled |
| `boss_double_b.svg` | [63:7980](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-7980) | 1236, 44, 110, 88 | original-labelled |
| `boss_rewrite.svg` | [63:8042](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-8042) | 1236, 44, 110, 88 | original-labelled |
| `ending_shutdown.svg` | [63:8884](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-8884) | 850, 353, 470, 372 | original-labelled |
| `ending_containment.svg` | [63:8931](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-8931) | 850, 353, 470, 372 | original-labelled |
| `ending_rewrite.svg` | [63:8976](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-8976) | 850, 353, 470, 372 | original-labelled |
| `gallery_shutdown.svg` | [63:9023](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-9023) | 1134, 346, 148, 100 | original-labelled |
| `gallery_containment.svg` | [63:9062](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-9062) | 1134, 481, 148, 100 | original-labelled |
| `gallery_rewrite.svg` | [63:9099](https://www.figma.com/design/qayMtNcPWfYPEc6OemVj0S?node-id=63-9099) | 1134, 616, 148, 100 | original-labelled |

**7 new vector-group occurrences, 17 layers labelled Original SVG.** A label is not proof of byte-identical art. The legacy paths and Git blob SHAs in asset-export-manifest.json are for comparison only, not replacements. All 24 requested exports are pending. The three ADMIN boss phase layers have equal bounds; verify before deduplication. Campaign and lab art may be different variants. ACT ECHO and LOOP lab show no art in the visible frame; existing assets must remain available, and review the exact callsite during visual parity. PixelHearts is marked Godot source and stays native.

## Validation
`python tools/figma_asset_bundle_check.py /path/to/exports.zip` checks the ZIP without extracting or modifying it, reports SHA-256, rejects missing/duplicate/unexpected SVG filenames, external links and whole-frame dimensions. It does not certify Figma origin or pixel equality. After actual export delivery, compare dimensions, transparency, colors, aspect ratio and original byte hashes, integrate the exact separate variants, then capture and compare native Godot renders. Cascadia Mono Regular is currently a system font preference, not a verified embedded font. No runtime edits, no Windows CI triggered, no temporary export URLs committed, no public release.

## Owner bundle received: 00.zip
Ten named icons are now integrated as the shared boss set (see manifest `received_bundle`). The 24 layer occurrences in the earlier checklist are not 24 unique files. Remaining exact artwork verification focuses on ACT 4 and any distinct variants, plus original-labelled act/ending plates. Do not mark the entire checklist complete merely because ten boss icons were delivered.
