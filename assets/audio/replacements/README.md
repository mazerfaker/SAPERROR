# SAPERROR SFX pack

Upload the prepared `SAPERROR_SFX_replacements.zip` here unchanged.
SHA-256: `79687ecf56bf8e4258cecc44f5ab869242d25f7b913e0715a38bdd51e57468ed`.

The Windows and UI workflows run `python tools/import_sfx_pack.py` before Godot import.
Local developers can run the same command. The generated WAV files are ignored by Git; the authoritative archive is tracked.
No archive: the previous audio is used. Invalid/partial archive: fail the build rather than silently mixing new and old sounds.
The source archive is excluded from the exported game; imported WAVs are included normally.
Private audition only until the original licenses are checked.

## Catalogue update (17 December 2026)
`SAPERROR_SFX_catalogue_13.zip` overlays exactly 13 user-selected events on the existing pack. All other events retain their current sounds. The importer validates both archive and per-WAV hashes; boot and shutdown preserve their full supplied duration. The physical power button keeps its separate `bios_power_on.ogg` recording. SHA-256: `6b0854d5a859ff34426e8e3fbbc5984ddf5f3a935ce374e3b1e59ff3b11ac340`.
