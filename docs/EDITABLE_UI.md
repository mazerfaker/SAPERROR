# Editable UI — pilot: main menu

Open `scenes/ui/main_menu.tscn` in Godot 4.8 and select the 2D workspace.
The actual running game instantiates this scene, not a mockup. Drag the controls or change Inspector > Layout > Transform > Position/Size. Ctrl+S, then F5 to test the entire game. F6 previews only the standalone screen without game services.

- Buttons, labels, divider, background and title geometry are scene properties. Edit font size under Theme Overrides > Font Sizes, and individual button style/font overrides as needed.
- Shared menu appearance: `scenes/ui/main_menu_theme.tres`. Change Button styles and Label/Button colors in the Theme editor. Normal mode uses that scene theme; accessibility contrast adjusts it at runtime. The original preview fonts are substituted with their imported counterparts at runtime when available.
- Node names are binding IDs: do not rename or delete existing nodes. The blinking caret follows the title automatically; its position/size are not independent.
- Static localized labels/buttons have metadata/translation_key. Change text in localization/visual.en.po and localization/visual.uk.po. Clear the metadata key to use the scene text unchanged in both languages.
- Statistics, guide visibility, save notices, continue availability and all actions are runtime data; do not hardcode them. Hidden alternatives can be selected in the scene tree.
- The CRT coordinate space is 1426 × 962. The room, CRT shader, audio, saves and other screens remain unchanged.
- The existing `terminal_ui.gd` adapter binds the scene's controls and retains localization, text fitting and sound events.

This is the first migration stage. Other screens still use native controls created in GDScript. Do not adjust the original archive hashes to change menu layout; edit the scene instead.
