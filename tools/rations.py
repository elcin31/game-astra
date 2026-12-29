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
# Clay dome, tile voussoirs, hearth, coals, stored fuel and a projecting ledge.
stone = ['9c6036','aa6447','894125','ab6b48','b56f52']
for row in range(5):
    for i in range(4):
        slab((.407*(i-1.5),0,.085+row*.166),(.399,1.34,.16),stone[(i*3+row)%5])
        if i in (0,3):
            slab((.708*(1 if i==3 else -1),.681,.085+row*.166),(.182,.053,.16),stone[(i+row)%5])
slab((0,.08,.865),(1.78,1.58,.088),'ceb184')
lathe(0,0,[(.905,.82,.71),(1.215,.805,.701),(1.452,.71,.64),(1.698,.503,.447),
           (1.819,.263,.236),(1.841,.134,.119)],'c18255',16)
# Project the firebox onto a short arched throat in front of the dome.
slab((0,.641,1.04),(.774,.235,.268),'3b211c')
for i in range(11):
    a=pi*i/11
    b=pi*(i+.959)/11
    def arc(t,r,y): return (r*cos(t),y,1.159+r*sin(t))
    points=[arc(a,.31,.78),arc(a,.454,.78),arc(b,.454,.78),arc(b,.31,.78)]
    face(points[::-1],stone[(i*3)%5])
    join(points,[(x,.392,z) for x,y,z in points],stone[i%5])
    face([(0,.766,1.14),arc(b+.018,.331,.766),arc(a,.331,.766)],'2f1914')
for s in (-1,1):
    for z in (.978,1.1):
        slab((s*.378,.691,z),(.14,.196,.12),stone[int(z*10)%5])
    for h in range(3):
        for k in range(3-h):
            x=s*(.888+h*.063+k*.125)
            rod((x,-.44,.075+h*.108),(x,.45+U(0,.1),.075+h*.108),.065,'66391e',6)
for i in range(11):
    ell((U(-.23,.23),.799,.934+U(0,.029)),(.048,.035,.034),random.choice(['f36c30','4a2415','c6310d']),5,2)
slab((0,.824,.89),(1.44,.59,.056),'b7926a')
loaf(.44,.937,.922)
loaf(-.46,.937,.922)
finish('Oven')
export('rations')
