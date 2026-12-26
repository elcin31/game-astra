"""Generate quays, Republican rostra and field tools in metres, Blender 4.3."""
from pathlib import Path
exec(Path(__file__).with_name('epoch.py').read_text().split('\nalexandria()')[0])
random.seed(929)
wood='855539'
rope='c49b63'
ocher='d3924b'
marine='17525b'
chalk='f1d7ad'
wall=['c8ac83','d6b88a','baa07e','d9c5a5']

def canopy(x,y,z,c):
    for s in [-1,1]:
        rod((x+1.85*s,y,0),(x+1.85*s,y,z),.065,wood)
        rod((x+1.85*s,y,z),(x+1.85*s,y+3.1,z+.78),.044,wood)
    rod((x-2,y,z),(x+2,y,z),.05,leather)
    for i in range(10):
        a=x-1.85+i*.37
        color=c if i not in (1,8) else chalk
        for j in range(6):
            def p(dx,k): return a+dx,y+k*.52,z+.13*k-.24*sin(pi*k/6)
            f=[p(0,j),p(.37,j),p(.37,j+1),p(0,j+1)]
            face(f,color); face(f[::-1],color)
        face([(a,y,z-.19),(a+.185,y,z-.32),(a+.37,y,z-.19),(a+.37,y,z),(a,y,z)],color)

def pulley(x,y):
    # Winch, braced mast, guy ropes, hook and a bundle of freight.
    for i in (-1,1):
        rod((x+i*.75,y,0),(x,y,5.2),.135,wood)
        rod((x+i*1.6,y-2,0),(x,y,5.2),.028,rope)
        rod((x+i*.68,y-.32,.91),(x+i*.68,y-.32,.02),.09,leather)
    rod((x,y,.78),(x-2.95,y,4.7),.12,wood)
    rod((x,y,5.2),(x-2.95,y,4.7),.04,rope)
    rod((x-.94,y-.32,.9),(x+.94,y-.32,.9),.16,wood)
    for i in range(13):
        k=x-.53+i*.085
        rod((k,y-.32,.9),(k+.06,y-.32,.9),.186,rope,10)
    rod((x-2.9,y,4.7),(x-2.9,y,2.1),.027,leather)
    rod((x-2.9,y-.13,4.68),(x-2.9,y+.13,4.68),.22,brass)
    for s in [-1,1]:
        rod((x-2.9,y,2.1),(x-2.9+s*.61,y,1.56),.031,rope)
    for i in range(4):slab((x-2.9,y,.98+.16*i),(1.28,1.1,.15),pick([wood,leather,'ac7347']))

def quay():
    hills(['596960','817860','5c6154'])
    skyline()
    pave(wall)
    for i in range(42):
        slab((6.82,-11+i*.78,.014),(4,.77,.036),pick(['95755c','89644a','aa8868']))
        for x in (5.16,8.35):rod((x,-11+i*.78,.02),(x,-11+i*.78,.04),.035,iron)
    for j in range(7):
        y=-10+j*5
        h=U(4.3,6.6)
        slab((-12,y,h*.5),(6,4.95,h),pick(['a35438','d6a559',marine,'c39467']))
        slab((-12,y,h),(6.5,5,.3),stone)
        for k in (0,1,2):
            slab((-8.96,y-1.51+k*1.51,h-1.26),(.17,.8,1.35),leather)
            slab((-8.85,y-1.51+k*1.51,h-1.85),(.3,1,.14),chalk)
        if j%2==0:
            pulley(9.38,y)
            for k in range(7):jar(-7.67+U(-.62,.35),y+U(-1.28,1.32),U(.75,1.38))
        rod((8.54,y,-2),(8.54,y,1.2),.18,wood,10)
        rod((8.54,y,.72),(8.54,y,.98),.22,rope,10)
        rod((8.54,y,.8),(8.54,y+2.5,.55),.044,rope,5)
        rod((8.54,y+2.5,.55),(8.54,y+5,.8),.044,rope,5)
        # Bank across the Cydnus.
        slab((44,y,1.48),(10,5.2,5.1),pick(wall))
        slab((44,y,4.25),(11,5.19,.54),porphyry)
        if j%2: palm(37,y,6)
    for x in range(-8,9,4):
        slab((x,23,2.6),(4,4,5.3),pick(wall))
        canopy(x,18.6,3.8,marine if x else ocher)
        for i in range(6):jar(x+U(-1.7,1.7),U(19.2,20.2),U(.61,1.37))
    for j in range(3):
        x=-7.65
        y=-9+10*j
        rod((x,y,0),(x,y,5),.09,leather)
        rod((x,y-.85,4.9),(x,y+.85,4.9),.055,brass)
        slab((x,y,3.71),(.045,1.48,2.34),marine)
        for k in [-1,1]:
            slab((x+.05,y+k*.62,3.71),(.04,.08,2.32),gold)
        for k in range(12):
            a=k*pi/6
            ell((x+.066,y+.39*sin(a),3.7+.39*cos(a)),(.042,.07,.07),gold,5,3)
    district('cydnus')

def rostra():
    skyline()
    pave(['cba77b','dabf96','d4b68f','b29270'])
    for s in [-1,1]:
        for i in range(9):
            y=i*4-11
            pillar(s*9.5,y)
            slab((s*10,y,6.38),(3,4,.85),pick(wall))
            slab((s*10,y,7.05),(3.3,4,.47),'a85437')
            slab((s*13,y,2.84),(2,4,6),pick(wall))
            if i%2:
                slab((s*8.9,y,4.24),(.08,1.87,3.6),porphyry)
                for k in (-1,1):slab((s*8.8,y+ k*.78,4.24),(.07,.08,3.6),gold)
    for y in [20,27]:
        for x in [-8,-4,0,4,8]:
            pillar(x,y)
    for h in range(3):
        slab((0,21,6.61+h*.33),(19+h*.58,8,.35),[porphyry,gold,stone][h])
    for h in range(15):
        slab((0,21,7.54+h*.19),(20-1.29*h,8,.19),porphyry if h<14 else brass)
    for i in range(6):slab((0,21+i*.4,.195*i),(19,5,.21),pick(wall))
    slab((0,17,.75),(11.3,3,1.55),porphyry)
    for z in [.21,1.47]:slab((0,17,z),(11.6,3.16,.23),stone)
    for i in range(-3,4):
        x=i*1.5
        rod((x,15.7,.74),(x,14.61,.53),.33,brass,8,.15)
        rod((x,15.4,.85),(x,15.08,1.2),.164,gold)
    for s in [-1,1]:
        for i in range(2):
            x=s*5.7
            y=i*1.+16.3
            rod((x,y,1.56),(x,y,5),.087,brass)
            slab((x,y,4.2),(1.17,.09,1.6),porphyry)
            rod((x-.73,y,5),(x+.73,y,5),.062,gold)
            ell((x,y-.07,4.27),(.29,.06,.29),gold)
    district('rostra')

def equipment():
    for k in range(12):
        t=k*pi/6
        slab((.83*cos(t),.83*sin(t),.35),(.26,.425,.68),pick(wall),t)
    lathe(0,0,[(.05,.96,.96),(.15,.96,.96)],stone,24)
    lathe(0,0,[(.48,.745,.745),(.52,.745,.745)],marine,24)
    for x in [-.73,.73]:
        rod((x,0,.5),(x,0,2.1),.065,wood)
    rod((-.96,0,2.06),(.96,0,2.06),.07,wood)
    rod((0,0,2.06),(0,0,.56),.024,rope)
    finish('Well')
    lathe(0,0,[(0,.15,.15),(.33,.19,.19)],wood)
    for z in [.04,.27]:
        lathe(0,0,[(z,.2,.2),(z+.026,.2,.2)],brass)
    lathe(0,0,[(.33,.18,.18),(.335,.18,.18)],'5aa4aa')
    finish('Pail')
    for s in [-1,1]:
        rod((s*.44,0,0),(0,0,1.25),.056,wood)
        slab((0,0,.64),(1.36,.63,.1),wood)
    for j in range(4):
        slab((0,0,.735+.066*j),(.66,.36,.065),leather if j<3 else chalk,j*.075)
    for j in range(5):slab((0,j*.042-.08,.972),(.43,.012,.01),black,.22)
    ell((.24,-.08,.98),(.043,.043,.028),'ac1b1a')
    finish('Tablets')
    for k in range(3):
        t=k*tau/3
        rod((.39*cos(t),.39*sin(t),0),(.18*cos(t),.18*sin(t),1),.04,brass)
    lathe(0,0,[(.8,.12,.12),(1.12,.39,.39),(1.18,.41,.41)],'805034')
    lathe(0,0,[(1.18,.4,.4),(1.21,.4,.4)],gold)
    finish('Brazier')
    for i in range(5):slab((0,0,.09+i*.15),(1.1,1.02,.135),pick([wood,'905933','a16740']))
    for s in [-1,1]:
        for t in [-1,1]:slab((s*.48,t*.52,.405),(.11,.12,.81),leather)
    for i in range(6):slab((-.47+.19*i,0,.79),(.18,1.12,.082),wood)
    finish('Crate')
    for z,r in [(0,.18),(.16,.12),(.75,.11),(1.3,.13)]:
        lathe(0,0,[(z,r,r),(z+.15,r,r)],brass)
    rod((0,0,0),(0,0,1.48),.076,wood)
    for k in range(4):
        t=k*pi/2
        x,y=.75*cos(t),.75*sin(t)
        rod((0,0,1.47),(x,y,1.47),.023,gold)
        rod((x,y,1.47),(x,y,.74),.009,chalk)
        ell((x,y,.72),(.035,.035,.092),brass,6,3)
    finish('Groma')
    for k in range(8):
        x=-1.05+k*.3
        slab((x,0,.06),(.29,1.6,.13),pick([wood,'aa7955','a56d43']))
        for s in [-1,1]:rod((x,s*.64,.09),(x,s*.64,.14),.022,iron,5)
    finish('Planks')
    for t in range(6):
        a=t*pi/3
        rod((0,0,.73),(.49*cos(a),0,.73+.49*sin(a)),.03,wood)
    for k in range(24):
        a=k*tau/24
        b=(k+1)*tau/24
        rod((.49*cos(a),0,.73+.49*sin(a)),(.49*cos(b),0,.73+.49*sin(b)),.048,brass)
    rod((0,-.17,.73),(0,.32,.73),.1,iron)
    finish('Windlass')
    for j in range(18):
        t=j*tau/18
        ell((.33*cos(t),.33*sin(t),.07),(.09,.09,.068),pick(['416341','1f4d38','5f753c']),6,3)
        if j%3==0:ell((.32*cos(t),.32*sin(t),.14),(.058,.058,.06),porphyry,6,4)
    finish('Wreath')
    for i in range(5):
        edge=i%2*.018
        slab((edge,0,.033+i*.047),(.53,.37,.045),pick([chalk,'ead9bb','d9c8ac']),.022*i)
        rod((-.257+edge,-.16,.031+i*.047),(-.257+edge,.16,.031+i*.047),.021,chalk,7)
    for x in [-.135,.135]:
        slab((x,0,.249),(.018,.377,.008),rope)
        for y in [-.188,.188]:
            slab((x,y,.121),(.018,.009,.246),rope)
    finish('Linen')
    # Irregular banks for the flooded road.
    for sign in (-1,1):
        for j in range(25):
            x=-9+j*.75
            z=sign*(1.9+.11*sin(x*2))
            ell((x,z,-.11),(.56,.28,.26),pick(['705640','64563c','555239']),7,3)
            if j%2==0:
                for k in range(4):
                    rod((x-.22+k*.095,z,.07),(x-.19+k*.079,z+.06,.23+U(.0,.21)),.022,'736e34',4)
    finish('Silt')
    export('implements')
quay()
rostra()
equipment()
