"""Original field bakery props. Blender 4.3, metres, vertex tints on the land atlas."""
from pathlib import Path
exec(Path(__file__).with_name('sculpt.py').read_text().split('catalog()')[0])
random.seed(97)
willow = ['a26131', 'c89355', 'd4a165','8d5427']
# An oval pannier. Braided rim, laths, alternating courses and side handles.
lathe(0,0,[(0,.308,.181),(.185,.366,.221),(.186,.352,.211),(.028,.29,.17)],willow[3],16)
for k in range(7):
    z=.027*k+.019
    w=.321+.008*k
    lathe(0,0,[(z-.009,w,.188+.006*k),(z+.009,w,.188+.006*k)],willow[k%3],16)
for i in range(20):
    a=tau*i/20
    rod((.317*cos(a),.188*sin(a),.012),(.378*cos(a),.231*sin(a),.194),.009,willow[(i+2)%4],4)
for s in (-1,1):
    rod((s*.434,-.086,.19),(s*.434,.086,.19),.021,willow[3],7)
    for k in (-1,1):
        rod((s*.332,k*.086,.164),(s*.434,k*.086,.19),.016,willow[0],6)
    for k in range(5):
        rod((s*.434,.009*k,.19),(s*.434,.009*k+.004,.19),.022,'dbb274',6)
# Panis quadratus. Radial scoring is modelled in the crown, not a pasted texture.
def loaf(x,y,z):
    lathe(x,y,[(z,.114,.114),(z+.042,.122,.122),(z+.051,.119,.119),
              (z+.065,.123,.123),(z+.076,.115,.115)],'ae5420',16)
    for i in range(8):
        def at(t,r,h):
            a=tau*(i+t)/8
            return (x+r*cos(a),y+r*sin(a),z+h)
        arch=[at(.02,.016,.105),at(.02,.094,.1),at(.49,.111,.098),
              at(.98,.094,.1),at(.98,.016,.105)]
        # Keep the cap upward facing and shadows in the incised channels.
        face(arch,tint('e7a044',U(.81,1.08)))
        join([(u,v,z+.074) for u,v,h in arch],arch,'c77731')
for x in (-.148,.148):
    loaf(x,0,.165)
loaf(0,-.049,.276)
finish('Panis')
# The upper stone and peg share a pivot at the spindle. A fixed stone stands
# on a splayed oak trestle. The player's basket sits beside it, never on the peg.
for i in range(3):
    a=tau*i/3
    rod((.36*cos(a),.36*sin(a),0),(.239*cos(a),.239*sin(a),.67),.063,'633826',7)
for z in [.35,.58]:
    lathe(0,0,[(z,.31,.31),(z+.071,.31,.31)],'935532',12)
lathe(0,0,[(.641,.31,.31),(.68,.365,.365),(.758,.36,.36),(.77,.344,.344)],'706053',16)
slab((0,.318,.697),(.203,.31,.056),'b48b64')
lathe(0,.456,[(0,.148,.148),(.341,.195,.195),(.364,.187,.187)],'8f4324',12)
lathe(0,.456,[(.365,.179,.179),(.411,.047,.047)],'e5cf9f',12)
finish('Mill')
lathe(0,0,[(.775,.339,.339),(.788,.36,.36),(.887,.356,.356),
    (.928,.249,.249),(.961,.13,.13),(.965,.079,.079),(.903,.061,.061)],'96816a',18)
lathe(.266,0,[(.91,.039,.039),(1.134,.028,.028),(1.166,.041,.041),(1.186,.035,.035)],'7d4227',8)
for i in range(12):
    a=tau*i/12
    rod((.348*cos(a),.348*sin(a),.81),(.36*cos(a),.36*sin(a),.86),.009,'77614d',4)
finish('Runner')
# A split hazel tally beside the bread list, with paired notches.
for x in [-.034,.034]:
    slab((x,0,.016),(.06,.388,.031),'c78b4b')
    for y in [-.13,-.1,-.07,.028,.058,.127]:
        slab((x,y,.033),(.059,.007,.004),'54271b')
finish('Tally')
export('rations')
