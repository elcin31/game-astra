"""Practice harpagō for the naval exercise. See Appian, Civil Wars V.118."""
from pathlib import Path
exec(Path(__file__).with_name('sculpt.py').read_text().split('catalog()')[0])
random.seed(118)
oak='92552e'
flax='d7b478'
metal='615955'
# Original training mount. Local X points towards the practice vessel.
for d in (-1,1):
    for a in (-.69,.67):
        slab((a,d*.39,.53),(.13,.15,1.05),oak)
        rod((a,d*.39,.24),(-a,d*.39,.88),.083,leather,5)
    slab((0,d*.39,.09),(1.96,.21,.18),leather)
    slab((.22,d*.39,.91),(2.3,.14,.18),oak)
    for h in [.18,.71]:
        slab((.67,d*.39,h),(.172,.171,.09),iron)
    for dx in [-.48,0,.51]:
        rod((dx,d*.46,.9),(dx,d*.5,.9),.041,brass,6)
    for k in range(8):
        a=k*tau/8
        rod((.58+.086*cos(a),d*.58+.086*sin(a),.75),
            (.58+.086*cos(a+.61),d*.58+.086*sin(a+.61),1.53),.028,flax,5)
    rod((.58,d*.58,1.13),(-.04,d*1.41,1.13),.082,oak,7,.055)
    rod((-.04,d*1.41,1.13),(-.94,0,1.13),.023,flax,5)
    for z in [.74,1.53]:
        lathe(.58,d*.58,[(z-.04,.16,.16),(z+.04,.16,.16)],brass,9)
for h in [.77,1.48]:
    slab((.58,0,h),(.34,1.78,.11),leather)
slab((0,0,.987),(2.49,.47,.12),oak)
for y in [-.21,.21]:
    slab((0,y,1.11),(2.49,.046,.16),brass)
finish('Mount')
rod((-1.11,0,0),(1.11,0,0),.074,oak,9)
for i in [-1,0,1]:
    rod((i-.09,0,0),(i+.09,0,0),.081,metal,9)
for j in range(4):
    a=j*pi/2
    path=[(.94,.01),(1.18,.15),(1.23,.33),(1.12,.41),(.83,.37)]
    pts=[(x,r*cos(a),r*sin(a)) for x,r in path]
    for k in range(4):
        rod(pts[k],pts[k+1],.049,iron,6,.007 if k==3 else .05)
for s in [-1,1]:
    points=[(s*1.15+.087*cos(i*tau/10),0,.087*sin(i*tau/10)) for i in range(10)]
    for i in range(10):rod(points[i-1],points[i],.023,brass,5)
finish('Grapnel')
for k in [-1,1]:
    rod((0,k*.041,0),(1,k*.041,0),.027,flax,5)
finish('Tow')
export('harpax')
