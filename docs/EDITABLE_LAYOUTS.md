# Editable SAPERROR UI — all screen families
Main menu is a native live scene at scenes/ui/main_menu.tscn. The remaining screen families use editable native Godot layout scenes in scenes/ui/layouts/. Their scene nodes are templates; live controls use their position, size and optional theme overrides while keeping the original game callbacks and conditional states. They are not screenshot backgrounds.

Open a layout in Godot 4.8 and use 2D and Inspector. Move or resize individual named template nodes, not their organizational groups. Keep metadata/layout_slot and metadata/base_rect unchanged. Repeated entries are independent where the underlying runtime positions differ. Conditional variants may overlap in the editor: temporarily hide alternatives for easier editing (runtime visibility still comes from game state). The shared header, divider and settings tabs are separate scenes. Fonts and colors can be overridden on template nodes. Live dynamic descriptions, locale, availability, countdowns and cell values are still generated in GDScript. Some dynamic text refits and custom gameplay states intentionally override visual styles. Actual game test is F5; F6 is a layout-only preview.

Fields are represented by editable area panels, not individual mines. Their controls and hitboxes are generated from the model. Classic and tutorial use square cells; boss boards retain the proper size/count. Do not edit the CRT contour or screen geometry to move menu content. The native raster is 1426×962. UI resources, saves, sound, CRT, live room and game logic remain intact.

## Scene inventory
- shared_chrome.tscn — 2 template nodes
- shared_header.tscn — 2 template nodes
- profiles.tscn — 9 template nodes
- bios.tscn — 1 template nodes
- round_result.tscn — 9 template nodes
- help.tscn — 2 template nodes
- settings_navigation.tscn — 4 template nodes
- settings_video.tscn — 10 template nodes
- settings_resolution.tscn — 17 template nodes
- settings_audio.tscn — 2 template nodes
- settings_audio_sliders.tscn — 8 template nodes
- game.tscn — 29 template nodes
- protocol_k30.tscn — 3 template nodes
- shop_modules.tscn — 16 template nodes
- shop_rewards.tscn — 11 template nodes
- shop_guided.tscn — 13 template nodes
- anomaly_lab.tscn — 13 template nodes
- boss_intro.tscn — 3 template nodes
- mode_select.tscn — 7 template nodes
- act_boot.tscn — 5 template nodes
- act_other.tscn — 11 template nodes
- campaign_boundary.tscn — 3 template nodes
- campaign_recovery.tscn — 4 template nodes
- campaign_route.tscn — 4 template nodes
- campaign_archive.tscn — 4 template nodes
- admin_intro.tscn — 4 template nodes
- ending_choice.tscn — 9 template nodes
- ending_scene.tscn — 5 template nodes
- collection.tscn — 4 template nodes
- ending_gallery.tscn — 6 template nodes
- free_complete.tscn — 3 template nodes
- archives.tscn — 5 template nodes
- archive_preview.tscn — 3 template nodes
- performance.tscn — 3 template nodes
- settings_accessibility.tscn — 7 template nodes
- pause.tscn — 5 template nodes
- content_warning.tscn — 5 template nodes
- confirm_run.tscn — 4 template nodes
- settings_text_scale.tscn — 7 template nodes
- game_tools.tscn — 8 template nodes
- tutorial_host.tscn — 1 template nodes
- challenge_host.tscn — 1 template nodes
- campaign_boss_host.tscn — 1 template nodes
- rewrite_trial_host.tscn — 1 template nodes
- classic_host.tscn — 1 template nodes
- classic_setup.tscn — 11 template nodes
- classic_play.tscn — 4 template nodes
- tutorial.tscn — 13 template nodes
- trial_standard.tscn — 19 template nodes
- trial_campaign.tscn — 10 template nodes
- trial_compact.tscn — 8 template nodes

## Known limits
The layout scenes use sample English captions and sample conditional positions; the running game is authoritative. The main menu is directly instantiated; other screens still use the existing GDScript controllers. Moving a field area is supported; resizing some nested/custom animation and tool slots is subject to their native runtime rules. Not every visual effect has been converted into a scene. Run Windows and visual regressions after edits.

The shared `scenes/ui/main_menu_theme.tres` now also supplies the normal runtime terminal theme. Individual controls can override it. The game reads serialized scene offsets, avoiding changes from preview font minimum sizes. Title caret follows its title rather than being an independent editable slot.

## Cell appearance
Open `scenes/ui/cell_states.tscn`. For each game family, edit the four cell sample buttons: Theme Overrides > Styles > Normal > Bg Color, Border Color and Border Width, and Theme Overrides > Colors > Font Color. Markers, corruption and accessibility states still override the base colors where necessary. Logical cell values, flags and board hitboxes remain controlled by the game. The sample text and size are only preview; use the field area templates to resize a whole board.
