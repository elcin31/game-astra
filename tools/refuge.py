"""Sabine farmstead on the fictional route."""
from pathlib import Path
exec(Path(__file__).with_name('epoch.py').read_text().split('\nalexandria()')[0])
hills(['949168','b1aa7d','797351'])
slab((0,0,-.52),(140,140,1),'99914d')
for j in range(34):
    x=1.86*sin(j*.144)
    for k in range(-2,3):
        slab((x+k*1.03,-12+j,-.052),(.999,.996,.092),pick(['ac956d','c4a283','b7936d']))
for side in [-1,1]:
    for j in range(-6,13):
        y=j*2
        x=side*8.46
        rod((x,y,-.1),(x,y,1.48),.077,leather)
        for k in range(2):rod((x,y,.61+k*.54),(x,y+2,.61+k*.54),.05,'70402b')
        for k in range(3):
            x1=side*U(9,12.4)
            h=U(1.7,3.8)
            rod((x1,y,0),(x1,y,h),.14,'58422c')
            for n in range(3):
                off=U(-1.28,1.28)
                ell((x1+off,y,h+U(-.46,.63)),(1.21,1.52,1.16),pick(['506334','758442','3d572d']),6,4)
        if j%3==0:
            x2=side*14
            lathe(x2,y,[(0,.58,.58),(2.,1.26,1.26),(6,.8,.8),(U(8,12),.11,.11)],'313f2b')
    for x in range(4):
        for y in range(8):
            ell((side*U(4.3,7.4),U(-11,20),0),(.62,.54,.27),pick(['718034','74643f','8c943e']),6,3)
    for y in [20,-12]:
        slab((side*6,y,2.),(7.,7.,4.1),stone)
        for j in range(-8,9):
            rod((side*6+j*.43,y,5.6),(side*6+j*.43,y-3.98,4.),.237,pick(['ac4c2b','ae5230','7e3420']),7)
            rod((side*6+j*.43,y,5.6),(side*6+j*.43,y+3.98,4.),.237,porphyry,7)
        for i in [-1,0,1]:
            slab((side*6+i*2,y,1.6),(1.3,7.12,2.4),'4e3323')
        slab((side*6,y,.47),(7.22,7.2,.89),porphyry)
    for n in range(7):jar(side*(7+U(-.27,.28)),12+n*.74,U(.87,1.24))
district('sabina')
