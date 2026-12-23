"""Generate Android adaptive launcher layers from the original vector eagle."""
from pathlib import Path
import cairosvg
art=Path('art')
icon=(art/'icon.svg').read_text()
mark=icon[icon.index('<g'):icon.index('</svg>')]
for output,body in [('background','<rect width="432" height="432" fill="#541823"/>'),
                    ('foreground','<g transform="translate(81 81) scale(0.5273)">'+mark+'</g>')]:
    content='<svg xmlns="http://www.w3.org/2000/svg" width="432" height="432">'+body+'</svg>'
    cairosvg.svg2png(bytestring=content.encode(),write_to=str(art/(output+'.png')))
    if output=='foreground':
        cairosvg.svg2png(bytestring=content.replace('#e9c78b','#ffffff').encode(),write_to=str(art/'mono.png'))
cairosvg.svg2png(url=str(art/'icon.svg'),write_to=str(art/'splash.png'),output_width=160,output_height=160)
