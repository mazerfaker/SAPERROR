# SAPERROR SFX pack

Upload the prepared `SAPERROR_SFX_replacements.zip` here unchanged.
SHA-256: `79687ecf56bf8e4258cecc44f5ab869242d25f7b913e0715a38bdd51e57468ed`.

The Windows and UI workflows run `python tools/import_sfx_pack.py` before Godot import.
Local developers can run the same command. The generated WAV files are ignored by Git; the authoritative archive is tracked.
No archive: the previous audio is used. Invalid/partial archive: fail the build rather than silently mixing new and old sounds.
The source archive is excluded from the exported game; imported WAVs are included normally.
Private audition only until the original licenses are checked.
