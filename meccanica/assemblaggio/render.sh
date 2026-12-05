#!/bin/sh
# Rigenera le immagini dell'assieme (serve OpenSCAD; su Linux senza schermo usa xvfb-run)
set -e
cd "$(dirname "$0")"
R="openscad --colorscheme=Tomorrow --viewall --autocenter"
O="--imgsize=3200,2600"; P="--imgsize=1800,1400"
command -v xvfb-run >/dev/null && R="xvfb-run -a $R"
$R -D 'vista="pianta"' $O --projection=o --camera=0,0,0,0,0,0,900   -o img/vista_alto.png   robot_assieme.scad
$R -D 'vista="fianco"' $O --projection=o --camera=0,0,0,90,0,0,900  -o img/vista_lato.png   robot_assieme.scad
$R -D 'vista="varco"' $O --projection=o --camera=0,0,0,90,0,90,900 -o img/vista_fronte_varco.png robot_assieme.scad
$R -D 'vista="assieme"' -D quote=false $P --projection=p --camera=0,0,0,60,0,35,900  -o img/iso.png robot_assieme.scad
$R -D 'vista="interni"' -D quote=false $P --projection=p --camera=0,0,0,55,0,30,900  -o img/iso_interni.png robot_assieme.scad
$R -D 'vista="interni"' -D quote=false $P --projection=p --camera=0,0,0,55,0,210,900 -o img/iso_interni_retro.png robot_assieme.scad
$R -D 'vista="interni"' -D quote=false -D 'modulo_baia="mop"' $P --projection=p --camera=0,0,0,55,0,30,900 -o img/iso_modulo_mop.png robot_assieme.scad
$R -D 'vista="assieme"' -D quote=false -D alpha_scocca=1 $P --projection=p --camera=0,0,0,65,0,325,900 -o img/iso_carrozzeria.png robot_assieme.scad
# ritaglio dei bordi vuoti (facoltativo, serve Python + Pillow)
python3 -c "
from PIL import Image, ImageChops; import glob
for f in glob.glob('img/*.png'):
    im=Image.open(f).convert('RGB'); bb=ImageChops.difference(im,Image.new('RGB',im.size,im.getpixel((0,0)))).getbbox()
    if bb: im.crop((max(0,bb[0]-30),max(0,bb[1]-30),min(im.width,bb[2]+30),min(im.height,bb[3]+30))).save(f)
" || true
