"""Original model of a Hellenistic river barge and port balance, metres, Blender 4.3.
Plutarch, Antony 26 informs the palette. Dimensions and structure are conjectural."""
from pathlib import Path
exec(Path(__file__).with_name('operations.py').read_text().split('def quay():')[0])
random.seed(4126)
plum='662540'
wine='8f314d'
indigo='3a3354'
bronze='b67c39'
gilt='e7b665'
silver='c8c0ab'
peacock='146065'
ebony='4d2d27'
linen='f8d7a2'

def band(points,r,c,n=6):
    for a,b in zip(points,points[1:]):
        rod(a,b,r,c,n)

# Sheer rises towards stern. Stations are taken along the keel.
def outline(t):
    return 2.04*(1-.954*abs(t)**3), 1.33+.36*t*t+.48*max(0,-t)**5

rail=[]
for s in (-1,1):
    rim=[]
    for i in range(25):
        t=i/12-1
        w,h=outline(t)
        rim.append([(s*w*r,t*7.7,z) for r,z in [(.42,-.49),(.78,.08),(.93,.31),
                  (1,.42),(1,.54),(.98,h-.34),(1.01,h-.27),(1,h-.1),(.98,h)]])
    for a,b in zip(rim,rim[1:]):
        for j,c in enumerate([ebony,wood,plum,gilt,peacock,bronze,plum,gilt]):
            q=[a[j],b[j],b[j+1],a[j+1]]
            face(q if s==1 else q[::-1],tint(c,U(.92,1.04)))
    rail.append([p[-1] for p in rim])
    for i in range(19):
        t=(i-9)/12
        w,h=outline(t)
        y=t*7.7
        rod((s*w,y,.77),(s*w,y,h-.37),.038,gilt,4)
        if i%2==0:
            rod((s*w,y,h-.12),(s*w,y,h+.38),.044,gilt,6)
            ell((s*w,y,h+.41),(.079,)*3,gilt,6,3)
        if i%2 and 3<i<15:
            for d,c,r in [(.02,gilt,.28),(.064,plum,.24),(.08,bronze,.09)]:
                rod((s*(w+d),y,h-.06),(s*(w+d+.056),y,h-.06),r,c,12)
    band([(s*outline((i-9)/12)[0],(i-9)*7.7/12,outline((i-9)/12)[1]+.28) for i in range(0,19,2)],.042,bronze)
    # Oar shafts are stationary at the landing.
    for i in range(11):
        y=-3.6+i*.74
        w,h=outline(y/7.7)
        rod((s*(w-.2),y,1.06),(s*(w+1.6),y-1.11,.25),.049,silver)
        rod((s*(w+1.6),y-1.11,.25),(s*(w+2.28),y-1.52,-.13),.125,silver,5,.06)
for i in range(24):
    face([rail[0][i],rail[1][i],rail[1][i+1],rail[0][i+1]],pick(['a56339','975237','854c32']))
for s in [-1,1]:
    keel=[(0,s*y,z) for y,z in [(7.52,-.45),(7.81,.69),(7.99,1.72),(7.88,2.24),(7.45,2.6)]]
    if s<0:keel.extend([(0,-6.91,2.75),(0,-6.36,2.66),(0,-5.98,2.29)])
    band(keel,.235,gilt,9)
    for i in range(7):
        dx=(i-3)*.153
        rod((0,s*7.56,2.52),(dx,s*(7.55+dx*.32),3.12-abs(dx)*.87),.108,gilt,6,.037)
# A shaded open pavilion with painted columns and hanging valances.
for x in (-1.24,1.24):
    for y in (-4.65,-2.91,-1.17):
        lathe(x,y,[(1.28,.179,.179),(1.56,.161,.161),(1.72,.1,.1),(3.24,.088,.088),
                   (3.4,.175,.175),(3.46,.146,.146)],gilt,9)
        rod((x,y,1.72),(x,y,3.21),.106,indigo,9)
        for z in (1.81,3.11):
            rod((x,y,z),(x,y,z+.05),.109,gilt,9)
    for i in range(12):
        y=-5.15+i*.39
        z=3.48-.39*(1-abs(sin(pi*i/4))*.7)
        slab((x*1.24,y,(3.49+z)/2),(.07,.392,3.5-z),wine)
        slab((x*1.24,y,z),(.078,.39,.067),gilt)
slab((0,-2.9,3.51),(3.25,4.91,.145),gilt)
lathe(0,-2.9,[(3.57,2.2,3.33),(3.75,1.8,2.83),(4.1,.55,1.61)],plum,4)
rod((0,-2.9,4.04),(0,-2.9,4.38),.16,gilt)
# Scalloped, billowing square sail with dyed selvedges. The yard is braced obliquely.
mast=2.1
rod((0,mast,1.27),(0,mast,7.99),.138,wood,10,.085)
rod((0,mast,7.92),(0,mast,8.24),.135,gilt)
def warp(x,y,z):
    return (x*.839-y*.545,mast+x*.545+y*.839,z)
rod(warp(-3.78,0,7.47),warp(3.78,0,7.47),.081,wood)
for s in (-1,1):
    for k in (-1,1):
        rod((0,mast,7.78),(s*1.67,mast+k*2.7,1.56),.021,rope,5)
    rod(warp(s*3.5,0,7.47),warp(0,0,7.94),.03,rope,5)
    rod(warp(s*3.08,.14,3.66),(s*1.5,4.91,1.45),.031,rope,5)
def cloth(i,j):
    a=i/20-1
    t=j/14
    return warp(a*(3.52-.43*t),.17+.77*sin(t*pi)+.077*sin(i*1.57),7.42-t*(3.29+.48*a*a)+.074*t*cos(i*1.57))
for i in range(40):
    for j in range(14):
        c=gilt if j in (1,12) or i in (1,38) else (wine if i%4 in [0,1] else plum)
        q=[cloth(i,j),cloth(i+1,j),cloth(i+1,j+1),cloth(i,j+1)]
        face(q,c);face(q[::-1],c)
finish("Thalamegos")
export('barge')

# Independent meshes have their pivot at the origin. The pans use the
# suspension point and counter-rotate when the beam tips.
for s in [-1,1]:
    for k in [-1,1]:
        lathe(s*.97,k*.406,[(.03,.099,.099),(.17,.082,.082),(.205,.063,.063),
          (.49,.052,.052),(.57,.083,.083),(.73,.09,.09)],wood,8)
    slab((s*.97,0,.24),(.078,.86,.084),wood)
slab((0,0,.25),(1.96,.07,.07),ebony)
for i in range(6):
    slab((0,-.55+i*.22,.758),(2.43,.217,.108),pick(['98522e','81452a','844529']))
slab((0,-.66,.714),(2.48,.06,.142),ebony)
for x in [-1.12,-.87,-.51,0,.51,.87,1.12]:
    rod((x,-.71,.718),(x,-.67,.718),.032,gilt,8)
# Textile runner and inlaid weight rests.
slab((0,.03,.815),(2.28,.97,.011),peacock)
for x in [-1.06,1.06]:
    slab((x,0,.823),(.047,.906,.005),gilt)
for x in [-.32,0,.32]:
    lathe(x,-.433,[(.824,.14,.14),(.833,.14,.14)],bronze,16)
    lathe(x,-.433,[(.834,.124,.124),(.84,.124,.124)],ebony,16)
for y in [-.09,.118]:
    lathe(0,y,[(.827,.139,.108),(.907,.111,.094),(1.03,.048,.045),(1.83,.04,.038),
               (1.94,.07,.06),(2.04,.071,.061),(2.12,.032,.032)],bronze)
    for z in [1.01,1.78,1.86]:
        rod((0,y,z),(0,y,z+.03),.06,gilt,10)
rod((0,-.174,2.04),(0,.184,2.04),.038,gilt,12)
for i in range(-4,5):
    x=i*.037
    rod((x,.03,2.45),(x*1.03,.03,2.49+.036*(i==0)),.011,gilt,5)
slab((0,.03,2.452),(.346,.047,.029),ebony)
rod((0,.12,2.04),(0,.056,2.45),.02,bronze)
finish("Stall")
for s in [-1,1]:
    rod((0,0,0),(s*.781,0,0),.043,gilt,9,.021)
    for j in range(1,9):
        x=s*j*.083
        rod((x,0,0),(x+.012,0,0),.046-.023*abs(x),ebony,7)
    ell((s*.78,0,0),(.05,)*3,bronze,8,4)
rod((0,0,0),(0,0,.46),.027,gilt,7,.0025)
finish("Beam")
def pan():
    for k in range(3):
        a=tau*k/3+.36
        rod((0,0,0),(.32*cos(a),.32*sin(a),-.685),.0085,bronze,5)
    lathe(0,0,[(-.788,.126,.126),(-.755,.253,.253),(-.69,.325,.325),
                (-.674,.325,.325),(-.68,.301,.301),(-.741,.242,.242)],gilt,24)
pan()
# Sealed purse and knotted drawstring.
lathe(0,0,[(-.736,.12,.1),(-.70,.167,.16),(-.606,.185,.16),
           (-.497,.145,.131),(-.422,.074,.071),(-.36,.096,.083)],'934132',12)
for i in range(9):
    a=tau*i/9
    rod((.139*cos(a),.128*sin(a),-.51),(.075*cos(a),.07*sin(a),-.416),.018,'b35a45',5,.009)
rod((0,0,-.44),(0,0,-.41),.09,rope,10)
band([(.03,-.08,-.42),(.093,-.126,-.51),(.061,-.19,-.604)],.008,rope)
rod((.06,-.198,-.61),(.06,-.165,-.61),.051,'91222b',10)
rod((.06,-.204,-.61),(.06,-.199,-.61),.028,gilt,6)
finish("Purse")
pan()
finish("Pan")
for j in range(3):
    sc=[.63,.8,1.][j]
    lathe(0,0,[(h*sc,r*sc,r*sc) for h,r in [(0,.089),(.022,.106),(.052,.109),
        (.13,.087),(.139,.061),(.16,.049),(.177,.059),(.199,.05)]],bronze,12)
    rod((0,0,.041*sc),(0,0,.055*sc),.111*sc,gilt,12)
    for i in range(1<<j):
        dx=(i-((1<<j)-1)*.5)*.032*sc
        rod((dx,-.101*sc,.076*sc),(dx,-.095*sc,.121*sc),.007*sc,ebony,4)
    finish('Weight'+str(1<<j))
export('libra')
