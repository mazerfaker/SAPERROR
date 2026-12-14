# New UI source archives (2026-12-14)

Upload both unchanged author ZIP files into this directory. The importer identifies them by their exact SHA-256, so their file names may remain unchanged.

- UA.zip — a158b3b10b5939680da08f88749a2622d2ac6c3e8cb9c8652751846e6f2c6f75
- SAPERROR — Game UI & UX _ v1.2 (11) (2).zip — b583868d1f3834c4e1053a4b096c65e0fd3aabce748b17f349f9235363fe243d

Windows and Figma QA import assets automatically before Godot imports the project. Local builds: install Pillow 11.3.0 and run python tools/import_new_ui.py before opening the editor. The generated directory is ignored by Git; original archives are authoritative. PNG screen references are not used as interactive screen backgrounds.

All 12 GIFs have six frames, 140 ms per frame and an infinite loop. The original GIF bytes stay in the archive; generated frame PNGs only remove the exact background color and crop common empty margins. The runtime fits them into native controls and applies CRT palette modulation. SHUTDOWN has no supplied GIF and retains its previous illustration. The reference progress bar remains a dynamic progress control, not a static 60% image. The Digital Numbers font was provided without a separate license notice; confirm distribution rights before publishing a public build.

No ZIP present: existing assets remain functional and CI reports that the new assets are pending. Imported animations and exact font resources are checked by the new QA test.
