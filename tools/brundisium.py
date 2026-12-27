"""Brundisium. Original south Italian port set, quay to the east."""
from pathlib import Path
exec(Path(__file__).with_name('operations.py').read_text().split('def quay():')[0])
random.seed(4093)
hills(['505745','69724d','435149'])
skyline()
pave(['ba9d7f','c4ab90','d2b88e','b8a185'])
for i in range(6):
    y=-9+i*5.2
    slab((-13,y,3.8),(7,5.15,8.4),pick([stone,'c28e55','d7b99f']))
    for h in (1.36,5.72):
        for k in (-1,1):
            slab((-9.46,y+1.23*k,h),(.12,1.81,2.77),leather)
            for s in (-1,1):
                slab((-9.33,y+1.23*k+.81*s,h),(.24,.17,2.79),wood)
            slab((-9.2,y+1.23*k,h+1.39),(.32,2.12,.25),wood)
    slab((-8.5,y,4.1),(2.6,5.27,.33),wood)
    for k in range(10):
        rod((-7.35,y-2.6+.52*k,4.22),(-7.35,y-2.6+.52*k,5.06),.04,wood)
    rod((-7.35,y-2.6,5.06),(-7.35,y+2.6,5.06),.08,wood)
    slab((-12,y,8.06),(8.2,5.25,.48),'aa543c')
    if i%2:
        canopy(-8.1,y-2.1,3.11,pick([grn,porphyry]))
        pulley(9.73,y+1.)
    for j in range(6):
        jar(-8.27+U(-.84,.85),y+U(-1.77,1.85),U(.75,1.34))
    for k in range(10):
        slab((7.4,y-2.4+.52*k,.01),(5.4,.51,.046),pick(['825033','986346','915433']))
    for x in (9.21,10.05):
        rod((x,y,-1),(x,y,.9),.21,wood)
        for h in (.55,.67,.79):
            rod((x,y,h),(x,y,h+.09),.23,rope)
    rod((9.21,y,.78),(9.21,y+2.6,.41),.043,rope)
    rod((9.21,y+2.6,.41),(9.21,y+5.2,.78),.043,rope)
# Open colonnade, public weigh-house and customs scales.
for x in range(-10,11,4):
    pillar(x,21)
    slab((x,26,3.3),(4.,.6,6.6),pick(wall))
    slab((x,25.6,2.1),(2.44,.32,4.24),leather)
    slab((x,23,6.56),(4.1,8.2,.58),stone)
    slab((x,23,6.99),(4.12,8.65,.29),porphyry)
    for i in range(6):
        jar(x+U(-1.4,1.4),U(18.64,20.36),U(.57,1.12))
for s in (-1,1):
    canopy(s*4.8,15.3,3.64,porphyry)
    slab((s*4.8,16.3,.51),(3.25,.89,1.),wood)
    for j in range(8):
        slab((s*4.8-1.42+.4*j,15.86,.51),(.36,.14,1.1),pick([wood,leather]))
    rod((s*4.8,16,1.),(s*4.8,16,2.36),.05,brass)
    rod((s*4.8-.96,16,2.28),(s*4.8+.96,16,2.28),.046,brass)
    for j in (-1,1):
        a=s*4.8+j*.83
        for k in (-1,1):
            rod((a,16,2.27),(a+.25*k,16,1.57),.015,gold)
        lathe(a,16,[(1.45,.14,.14),(1.57,.29,.29)],brass)
district('brundisium')
