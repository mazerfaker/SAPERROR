# SAPERROR — редагування інтерфейсу в Godot

1. Відкрий проєкт у Godot 4.8, обери вкладку 2D.
2. У FileSystem відкрий scenes/ui/main_menu.tscn — головне меню.
3. Для інших екранів відкрий scenes/ui/layouts/ і вибери потрібний файл.
4. Виділи елемент у дереві Scene. Переміщуй мишкою, змінюй Layout > Transform > Position/Size; для стилю користуйся Theme Overrides.
5. Спільні кольори, кнопки та шрифти — scenes/ui/main_menu_theme.tres.
6. Кольори клітинок усіх режимів — scenes/ui/cell_states.tscn.
7. Ctrl+S, F5 — перевір у справжній грі. F6 — лише попередній перегляд обраної сцени.

## Де що знаходиться
- mode_select / profiles — режими та складність
- settings_video / settings_audio / settings_accessibility / settings_resolution / settings_text_scale — налаштування
- settings_navigation / settings_audio_sliders — спільні вкладки й повзунки
- game / game_tools — основний ігровий екран і додаткові дії
- classic_setup / classic_play — CLASSIC
- tutorial — навчання
- trial_standard / trial_campaign / trial_compact — боси та аномалії
- boss_intro — заставки босів
- act_boot / act_other / admin_intro — сюжетні екрани
- shop_rewards / shop_modules / shop_guided — нагороди та магазин
- ending_choice / ending_scene / ending_gallery — фінали
- collection / archives / archive_preview — колекція
- pause / round_result / confirm_run / content_warning — пауза, результати та службові екрани
- bios / protocol_k30 / performance — системні екрани
- shared_header / shared_chrome — спільний заголовок і розділювач.

Головне меню є повноцінною живою сценою. Інші екрани використовують сцени-шаблони, координати і стилі яких читає ігровий контролер. Тому не змінюй metadata/layout_slot і metadata/base_rect, не видаляй наявні елементи. Групи — лише для зручності перегляду. Деякі умовні стани в редакторі накладаються один на одного; у грі відображається потрібний стан. Текст із даними, таймери, прогрес, кількість клітинок, здоров'я й поведінка кнопок залишаються програмними. Тексти перекладів — localization/visual.en.po та visual.uk.po. Зовнішня сцена кімнати і CRT не змінюються.

Після зміни макета перевір обидві мови й усі складності. Не редагуй оригінальні ZIP-архіви ресурсів, щоб змінити розташування UI.
