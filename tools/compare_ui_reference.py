"""Review native CRT captures against the exact supplied Figma PNGs."""
from pathlib import Path
from PIL import Image,ImageChops,ImageDraw,ImageStat
import csv,io,zipfile
root=Path(__file__).resolve().parents[1]
qa=root/"build/logs/ui-refinement"
out=qa/"reference-comparison"
out.mkdir(parents=True,exist_ok=True)
mapping={
"menu":"uk_01_menu","lab":"uk_13_lab","settings_video":"uk_02_settings","settings_audio":"uk_02_audio","settings_access":"uk_02_accessibility","protocol":"uk_03_protocol","difficulty":"uk_07_profiles","confirm":"uk_08_confirm","act_boot":"uk_09_act_intro","game":"uk_10_game_hud","pause":"uk_09_pause","reward":"uk_12_reward","collection":"uk_14_collection","tutorial":"uk_16_tutorial_1","classic_setup":"uk_04_classic_setup_0","classic_play":"uk_06_classic_play_0","act_admin":"uk_18_act_10","ending_choice_locked":"uk_21_final_locked","ending_choice":"uk_21_final_trial","ending_choice_ready":"uk_21_final_ready","ending_gallery":"uk_23_gallery","archives":"uk_24_archives",
**{f"boss_{x}_lab":f"uk_15_lab_{x}" for x in ("loop","double","watcher","liar","mimic","null","instability","magnet")},
**{f"archive_route_{i:02}":f"uk_19_route_{i}" for i in (2,5,8)},
**{f"archive_{i:02}":f"uk_20_record_{i}" for i in (2,5,8)},
**{f"ending_{x}":f"uk_22_ending_{x}" for x in ("shutdown","containment","rewrite")},
"boss_loop":"uk_17_boss_3","boss_watcher":"uk_17_boss_6","boss_liar":"uk_17_boss_9","boss_admin":"uk_17_boss_10"}
archive=root/"assets/ui/new_ui/UA.zip"
with zipfile.ZipFile(archive) as z,(out/"comparison.csv").open("w",newline="",encoding="utf-8-sig") as file:
    writer=csv.writer(file)
    writer.writerow(["reference","capture","mean_absolute_rgb_difference_0_to_255","review_status"])
    matched=0
    for reference,capture in mapping.items():
        path=qa/"native"/(capture+".png")
        if not path.is_file():
            writer.writerow([reference,capture,"","capture missing"])
            continue
        a=Image.open(io.BytesIO(z.read("UA/"+reference+".png"))).convert("RGB").resize((1426,962),Image.Resampling.LANCZOS)
        b=Image.open(path).convert("RGB")
        if b.size!=a.size: raise ValueError(f"Unexpected capture size: {path}")
        diff=ImageChops.difference(a,b)
        score=sum(ImageStat.Stat(diff).mean)/3
        canvas=Image.new("RGB",(1426*2,1004),(14,20,17))
        canvas.paste(a,(0,42));canvas.paste(b,(1426,42))
        draw=ImageDraw.Draw(canvas)
        draw.text((12,12),"APPROVED FIGMA PNG / "+reference,fill="white")
        draw.text((1438,12),"ACTUAL GODOT CRT / "+capture,fill="white")
        canvas.save(out/(reference+".jpg"),quality=90)
        diff.save(out/(reference+"_difference.png"))
        writer.writerow([reference,capture,round(score,3),"manual review required"])
        matched+=1
    print(f"UI_REFERENCE_COMPARISON pairs={matched} mapped={len(mapping)}; manual review required")
