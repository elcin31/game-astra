"""Stone mantle, laurel leaves and royal fillet for the council portrait."""
from pathlib import Path
exec(Path(__file__).with_name('sculpt.py').read_text().split('catalog()')[0])
lathe(0,0,[(-.19,.32,.18),(-.116,.245,.14),(-.065,.148,.098),(-.02,.087,.08),(.075,.079,.081)],'ddc3a9',28)
for i in range(13):
    p=None
    for j in range(23):
        t=j/22
        x=t*.51-.255
        q=(x,.052+.11*sin(t*pi)+.003*i,-.09-.13*sin(t*pi)**2+.073*t-.009*i)
        if p:rod(p,q,.013,'bba794' if i%2 else 'ece0d1')
        p=q
finish('Drape')
for s in [-1,1]:
    for j in range(13):
        t=j*.197-1.42
        p=(s*.122*cos(t),.13*sin(t),.193+.036*sin(t))
        q=(s*.134*cos(t+.28),.138*sin(t+.28),p[2]+.025)
        rod(p,q,.013,'e2af4c',8,.001)
finish('Laurel')
lathe(0,0,[(.188,.127,.138),(.193,.129,.139),(.202,.129,.14),(.207,.127,.138)],'ffd47c',36)
ell((0,.14,.196),(.017,.01,.021),'16848a')
finish('Diadem')
export('intaglio')
