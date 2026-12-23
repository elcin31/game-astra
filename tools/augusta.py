"""Augustan court, a peristyle in Campania and a Germanic causeway."""
from pathlib import Path
exec(Path(__file__).with_name('epoch.py').read_text().split('\nalexandria()')[0])
def villa():
    pave(['c79478','c08770','b97554','b3694f'])
    hills(['777246','948d63','63603d'])
    for s in [-1,1]:
        slab((s*12,4,2.1),(1,34,5.2),porphyry)
        for y in range(-10,22,5):
            pillar(8.82*s,y)
            slab((s*10,y,6.39),(5,5,.36),stone)
            slab((s*10,y,6.79),(5.5,5,.47),'a24d31')
            slab((s*11.41,y,2.64),(.11,4.46,3.98),gold)
            slab((s*11.32,y,2.64),(.11,4.36,3.81),grn)
            for x in range(3):jar(s*8.15,y+1+x*.57,U(.49,1.08))
        for y in range(-10,21,2):
            x=s*7.9
            slab((x,y,.35),(.94,2,.81),stone)
            for n in range(8):
                ell((x+U(-.32,.32),y+U(-1,1),U(.79,1.26)),(.42,.51,.47),pick(['344524','61783b','47552f']),7,4)
        for y in [-12,21]:
            pillar(5.5*s,y)
            pillar(2.4*s,y)
            slab((s*7.2,y,2.6),(8,1,6),porphyry)
            slab((s*6.2,y,6.47),(12.4,2.4,.51),leather)
            slab((s*6.2,y,6.9),(12.4,2.76,.42),porphyry)
        for x in range(12):
            y=U(23,36)
            h=U(6,12)
            v=s*U(2,20)
            lathe(v,y,[(0,.41,.41),(2,.84,.84),(.5*h,1,1),(h,.06,.06)],pick(['3a4525','465329','414726']),8)
    for i in range(-10,18):
        for x in [-2.7,2.7]:slab((x,i,0),(.68,.968,.022),pick([stone,grn]))
    district('nola')
def city():
    pave(['e1c4a4','dbbc98','d2bbaa'])
    skyline()
    for s in [-1,1]:
        for y in range(-11,21,4):
            pillar(9*s,y)
            slab((9*s,y,6.6),(2,4.01,.71),stone)
            slab((9*s,y,7.14),(2.24,4.02,.36),porphyry)
            slab((12*s,y,3.3),(1.2,4.04,7),pick([porphyry,'913327','7a221d']))
            if y%8==1:
                slab((8.4*s,y-.6,4.04),(1.48,.21,3.54),porphyry)
                for j in [-1,1]:slab((8.4*s+.69*j,y-.73,4.04),(.08,.14,3.52),gold)
                for j in range(12):
                    a=tau*j/12
                    ell((8.4*s+.37*cos(a),y-.84,4.3+.64*sin(a)),(.09,.064,.13),gold,5,3)
        slab((s*8.4,23,4.6),(4.5,7,9.5),stone)
        for y in [-11,21]:slab((s*8.6,y,.38),(5.8,1.4,.91),stone)
    for i in range(8):
        slab((0,21+i*.5,i*.28),(20-i*.34,5,.31),stone)
    for x in range(-8,9,4):pillar(x,23)
    for x in [-6,-2,2,6]:
        pillar(x,21)
        slab((x,21,7.25),(4.1,4,1.93),'ede2c9')
        slab((x,21,7.91),(4.1,4.22,.34),brass)
    face([(-9,18.79,8.2),(9,18.79,8.2),(0,18.79,11.86)],'8b3022')
    for s in [-1,1]:
        rod((0,18.79,11.86),(s*9,18.79,8.2),.34,stone)
        for i in range(1,9):
            ell((s*(.14+i*.34),18.6,8.55+i*.19),(.72,.19,.3),gold,7,4)
    for x in [-4,0,4]:
        for j in range(13):
            slab((x,j*2.35-10,.011),(.88,.88,.04),porphyry,pi/4)
    for i in range(14):slab((0,26,2+i*.43),(17,1,.42),stone)
    district('augusta')
def forest():
    slab((0,0,-.34),(134,143,.62),'494125')
    for y in range(-14,25):
        x=sin(y*.19)*1.69
        slab((x,y,-.066),(7.2,1.03,.12),pick(['624730','6b4c31','64462d']),.04*cos(y*.24))
        for s in [-1,1]:
            for j in range(5):
                x=s*U(8.1,15)
                ell((x,y,.01),(U(.49,1.38),1.71,U(.46,1.62)),pick(['4a4638','5c563c','383931']),6,3)
            for j in range(9):
                x=s*U(2.91,8.)
                ell((x,y+U(-.46,.46),0),(.17,.13,.06),'74562f',4,2)
    for y in range(-8,16,3):
        rod((-7.88,y-.5,.2),(-7.88,y+2.7,1.),.26,'37281b')
        for k in range(6):
            rod((-7.87,y+k*.51,0),(-7.72,y+k*.51,1.83),.124,'65442c',6,.016)
    district('germania')
villa()
city()
forest()
