"""Import the approved New UI archive exports without Figma API access."""
from pathlib import Path
import argparse, hashlib, io, json, shutil, zipfile

ROOT = Path(__file__).resolve().parents[1]
UA_SHA = 'a158b3b10b5939680da08f88749a2622d2ac6c3e8cb9c8652751846e6f2c6f75'
CONTROLS_SHA = 'b583868d1f3834c4e1053a4b096c65e0fd3aabce748b17f349f9235363fe243d'
BOSSES = ('ADMIN','DOUBLE','INSTABILITY','LIAR','LOOP','MAGNET','MIMIC','NULL','REWRITE','WATCHER')
SVG_NAMES = {'00/Terminal/Progress 60%.svg':'progress_reference.svg','00/PixelHearts/Vector.svg':'heart_empty.svg','00/Vector.svg':'heart_full.svg','00/flazhok 1.svg':'flag.svg','UA/arrorR 1.svg':'gallery_arrow.svg','00/arrorR.svg':'small_arrow.svg'}
FONT_NAMES = {'Fonts/PublicPixel.ttf':'PublicPixel.ttf','Fonts/DotGothic16-Regular.ttf':'DotGothic16-Regular.ttf','Fonts/DigitalNumbers-Regular.ttf':'DigitalNumbers-Regular.ttf','Fonts/License.txt':'PublicPixel-LICENSE.txt','Fonts/LICENSE (2).txt':'DotGothic16-OFL.txt'}

def sha(data): return hashlib.sha256(data).hexdigest()

def import_ui(source, output):
    archives = {sha(p.read_bytes()):p for p in source.glob('*.zip')}
    if UA_SHA not in archives and CONTROLS_SHA not in archives:
        if list(source.glob('*.zip')):
            raise SystemExit('New UI archive present but neither approved SHA-256 matches')
        print('NEW_UI_ASSETS pending: upload both original ZIPs'); return
    from PIL import Image, ImageChops
    temp = output.with_name(output.name+'_tmp')
    if temp.exists(): shutil.rmtree(temp)
    temp.mkdir(parents=True)
    manifest={'source_sha256':{},'animations':{},'controls':{},'fonts':{}}
    if UA_SHA in archives:
        manifest['source_sha256']['UA']=UA_SHA
        with zipfile.ZipFile(archives[UA_SHA]) as z:
            for path,name in FONT_NAMES.items():
                b=z.read(path); p=temp/'fonts'/name; p.parent.mkdir(exist_ok=True); p.write_bytes(b)
                manifest['fonts'][name]=sha(b)
            ids={}
            for path in z.namelist():
                if not path.startswith('GIF/') or not path.endswith('.gif'): continue
                stem=Path(path).name.split('_glitch')[0]
                key='ENDING_'+stem if 'green-ascii' in path else stem
                if key in ids: raise ValueError(f'duplicate GIF {key}')
                ids[key]=path
            if set(ids)!=set(BOSSES)|{'ENDING_CONTAINMENT','ENDING_REWRITE'}: raise ValueError('missing or unexpected GIF')
            for key,path in sorted(ids.items()):
                raw=z.read(path); gif=Image.open(io.BytesIO(raw)); frames=[]; durations=[]; bbox=None
                for i in range(gif.n_frames):
                    gif.seek(i); rgba=gif.convert('RGBA'); durations.append(gif.info.get('duration',0))
                    rgb=rgba.convert('RGB'); bg=rgb.getpixel((0,0)); diff=ImageChops.difference(rgb,Image.new('RGB',rgb.size,bg))
                    # Remove only the exact opaque background color; preserve all other RGB values.
                    r,g,b=diff.split(); mask=ImageChops.lighter(ImageChops.lighter(r,g),b).point(lambda n: 255 if n else 0)
                    rgba.putalpha(ImageChops.multiply(rgba.getchannel('A'),mask))
                    box=rgba.getbbox()
                    if box: bbox=box if bbox is None else (min(bbox[0],box[0]),min(bbox[1],box[1]),max(bbox[2],box[2]),max(bbox[3],box[3]))
                    frames.append(rgba)
                if len(frames)!=6 or durations!=[140]*6 or gif.info.get('loop')!=0 or bbox is None: raise ValueError(f'unexpected GIF timing/frames {key}')
                dest=temp/'frames'/key; dest.mkdir(parents=True)
                hashes=[]
                for i,frame in enumerate(frames):
                    p=dest/f'{i:02}.png'; frame.crop(bbox).save(p); hashes.append(sha(p.read_bytes()))
                manifest['animations'][key]={'gif_sha256':sha(raw),'original_size':list(gif.size),'crop':list(bbox),'durations_ms':durations,'loop':0,'frame_sha256':hashes}
    if CONTROLS_SHA in archives:
        manifest['source_sha256']['controls']=CONTROLS_SHA
        with zipfile.ZipFile(archives[CONTROLS_SHA]) as z:
            for path,name in SVG_NAMES.items():
                b=z.read(path); p=temp/'controls'/name; p.parent.mkdir(exist_ok=True); p.write_bytes(b); manifest['controls'][name]=sha(b)
    (temp/'manifest.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
    if output.exists(): shutil.rmtree(output)
    temp.rename(output)
    print(f'NEW_UI_ASSETS animations={len(manifest["animations"])} controls={len(manifest["controls"])} fonts={len(manifest["fonts"])}')

if __name__=='__main__':
    parser=argparse.ArgumentParser(); parser.add_argument('--source-dir',type=Path,default=ROOT/'assets/ui/new_ui'); parser.add_argument('--output-dir',type=Path,default=ROOT/'assets/ui/new_ui/generated'); args=parser.parse_args(); import_ui(args.source_dir,args.output_dir)
