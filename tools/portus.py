"""Portus Iulius in 37 BC. Original practice basin, shipsheds and lead lines.
Blender 4.3.2, metres. X east, Y north, Z up. Reuses the district palette."""
from pathlib import Path
exec(Path(__file__).with_name('operations.py').read_text().split('def quay():')[0])
random.seed(3708)
pine = ['9c6541','a06e46','875635','935c3b','885236','ad7750']
aged = ['6b4c37','5a3d2c','775035']
tufa = ['b8a88c','ccb594','c7b297','ae9b7c']
red='933e32'
tile='ae5037'
green='285b57'
canvas='e1c799'

def cypress(x,y,h):
    rod((x,y,-.4),(x,y,.38*h),.125,wood,5)
    lathe(x,y,[(.13*h,.26,.27),(.37*h,.65,.64),(.68*h,.48,.45),
               (h,.05,.05)],pick(['304533','3f5436','263e32','4e5e3a']),7)

def shed(x,y,span=4.8,height=4.5):
    # Sloping slipway sheds. Through beams and exposed gable trusses.
    w=span*.5
    for s in (-1,1):
        a=x+s*w
        for b in (y,y+4,y+8):
            slab((a,b,.36),(.61,.63,1.4),pick(tufa))
            slab((a,b,height*.5),(.27,.29,height),wood)
            rod((a,b,height-1.09),(a-s*1.14,b,height),.13,leather,4)
        slab((a,y+4,height-.18),(.26,9,.29),wood)
        rod((a,y-.55,height),(x,y-.55,height+1.29),.14,wood,4)
        b=a+s*.48
        for i in range(6):
            z1=height+1.45-1.55*i/6
            z2=height+1.45-1.55*(i+1)/6
            quad=[(x+(b-x)*i/6,y-.64,z1),(x+(b-x)*(i+1)/6,y-.64,z2),
                  (x+(b-x)*(i+1)/6,y+9,z2),(x+(b-x)*i/6,y+9,z1)]
            face(quad,pick([tile,'bf6449','974633']))
            face(quad[::-1],leather)
            rod(quad[0],quad[3],.056,'cd7952',5)
        for i in range(6):
            rod((a-s*.16,y+.43+i*.31,.02),(a-s*.86,y+.43+i*.31,height-.47),.061,rope,5)
    slab((x,y,height),(span+.56,.29,.26),leather)
    rod((x,y,height),(x,y,height+1.28),.125,wood,4)
    slab((x,y+8.5,2.1),(span,.22,5),pick(aged))
    for j in range(4):
        slab((x,y+1.13*j,.055),(span*.88,.2,.17),pick(aged))
    # A pitch-coated hull on the ways.
    def section(v):
        w=(.14+sin(min(1,v)*1.57))*span*.28
        z=.26+.76*(1-v)**3
        return [(x+dx*w,y+.1+v*7,z+dz) for dx,dz in
                [(-1,1.2),(-.83,.47),(0,0),(.83,.47),(1,1.2)]]
    for j in range(6):
        a,b=section(j/6),section((j+1)/6)
        join(a,b,pick(aged),False)
        join(b,a,wood,False)
        for k in (0,-1):
            rod(a[k],b[k],.086,red if x<0 else ocher,5)

hills(['697356','566548','717b5c','46573d'])
# Eastern ridge and the distant cut through the spit.
for y in [-33,-22,-12,-2,9,38,53]:
    ell((43,y,-1.7),(12,11,U(3.2,5.8)),pick(['897651','7d8151','706849']),10,4)
    for k in range(3):
        cypress(U(37,44),y+U(-4,4),U(4.5,7.9))
for x in [-18,-11,-4,3,10,17,24]:
    slab((x,22,-.76),(7.13,8,1.51),pick(tufa))
    shed(x,20,6.65,U(3.5,4.35))
    if x in [-11,3,24]:
        for dx in (0,2):cypress(x+dx,29,U(9,13))
# Limewashed warehouses and a villa garden on the far side of the water.
for i in range(7):
    x=39.+sin(i)*1.45
    y=-19+i*4.44
    h=U(4.2,6.2)
    slab((x,y,h*.5),(4.1,4.42,h),pick(wall))
    for k in (-1,1):
        for j in [h-1.1,h-3.1]:
            slab((x-2.055,y+k*1.1,j),(.09,.76,1.4),leather)
        rod((x+1.93*k,y-2.24,h),(x,y-2.24,h+1.1),.115,tile,6)
        pair=[(x,y-2.34,h+1.16),(x+2.35*k,y-2.34,h),(x+2.35*k,y+2.34,h),(x,y+2.34,h+1.16)]
        face(pair if k>0 else pair[::-1],pick([tile,'8c3931','cb6a48']))
        face([pair[0],pair[1],(x,y-2.34,h)],stone)
    if i%2: cypress(x-4.1,y-2,7.36)
# Western carpenters' yard. Its footings stay outside the old walkable save envelope.
slab((-4.33,4,-.56),(16.89,32,1.),'6b5740')
for i in range(27):
    for j in range(7):
        slab((-10.84+2.28*j,i*1.2-11.4,-.067),(2.265,1.187,.125),pick(tufa))
for y in [-7,1,9,17]:
    slab((-11,y,1.83),(5.,7.98,4.37),pick(wall))
    slab((-8.46,y,.56),(.11,7.96,1.17),red)
    for k in [-2,0,2]:
        slab((-8.39,y+k,1.55),(.12,1.63,3.15),leather)
        slab((-8.16,y+k,3.13),(.46,2.07,.23),wood)
    slab((-10,y,4.09),(7.6,8.2,.26),tile)
    for k in [-3.6,0]:
        slab((-7.55,y+k,2),(.17,.17,4.),pick(aged))
        rod((-7.55,y+k,2.88),(-7.55,y+k+1,3.9),.088,wood,4)
    for k in range(5):
        rod((-7.18,y-1.83,.14+.2*k),(-7.18,y+1.76,.14+.2*k),.126,pick(pine),8)
    for i in range(2):jar(-6.98,y+2.25+i*.64,.91)
# Broad pine apron with three reinforced sounding stations, clear to x=7.66.
for i in range(82):
    y=-11.8+.39*i
    slab((5.68,y,-.13),(4.55,.381,.26),pick(pine))
for y in range(-10,21,2):
    rod((7.73,y,-1),(7.73,y,.43),.171,pick(aged),8)
    rod((7.73,y,.26),(7.73,y,.4),.183,rope,8)
    slab((7.86,y,-.27),(.29,2.02,.29),leather)
for y in [-2,6,14]:
    for s in (-1,1):
        slab((4.04,y+s*.23,-.025),(1.41,.136,.065),brass)
    pulley(9.3,y)
for y in [10,-6]:
    canopy(-4.94,y,3.03,marine if y>0 else red)
    for i in range(3):
        jar(-6.53,y+i*.61,1.12)
for i in range(9):
    x=12.8+(i%2)*6
    y=-10.+i*3.6
    rod((x,y,-.85),(x,y,1.21),.074,wood,6)
    for j in range(3):
        rod((x,y,.63+j*.21),(x,y,.84+j*.21),.105,chalk if j==1 else (green if i%2 else red),6)
district('portus')
# Repeated stations share the mesh. The rod at local x=1.48 projects over the basin.
for s in [-1,1]:
    slab((0,s*.41,.65),(.16,.15,1.3),wood)
    rod((-.46,s*.41,.03),(0,s*.41,.82),.076,leather,4)
    slab((0,s*.41,.19),(.188,.18,.12),brass)
    slab((0,s*.41,1.13),(.187,.18,.108),brass)
# The support is on the far cheek. The player can see the lead through the frame.
rod((0,.41,.33),(.04,.41,2.27),.09,wood,6)
rod((0,.41,1.26),(1.04,1.,2.1),.072,wood,5)
rod((-.28,.26,2.1),(1.6,1.3,2.1),.096,pine[1],5)
rod((1.48,1.14,2.03),(1.48,1.29,2.03),.124,brass,10)
rod((-.1,.03,1.19),(-.1,.03,2.237),.026,rope,5)
rod((-.1,.03,2.237),(1.48,1.22,2.151),.021,rope,5)
finish('Davit')
rod((0,-.55,0),(0,.55,0),.089,wood,8)
for i in range(13):
    rod((0,-.31+.048*i,0),(0,-.266+.048*i,0),.174,rope if i%3 else ocher,10)
for s in (-1,1):
    rod((0,s*.31,0),(0,s*.38,0),.233,leather,10)
    rod((0,s*.46,0),(.267,s*.46,0),.036,brass,6)
    rod((.267,s*.46,0),(.267,s*.7,0),.046,wood,6)
finish('Reel')
rod((0,0,0),(0,0,-1),.022,rope,5)
finish('Line')
lathe(0,0,[(-.29,.108,.108),(-.24,.095,.095),(-.067,.06,.06),(-.02,.033,.033)],iron,10)
rod((0,0,-.085),(0,0,.03),.041,brass,6)
finish('Plummet')
# Downward pennant becomes the reading strip when a sounding has been secured.
for i in range(7):
    slab((0,0,-.06-i*.12),(.133,.078,.115),red if i%2 else chalk)
finish('Gauge')
export('sounding')
