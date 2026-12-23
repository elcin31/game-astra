"""Marshes, siege works and two linked boarding decks."""
from pathlib import Path
exec(Path(__file__).with_name('epoch.py').read_text().split('\nalexandria()')[0])
def deck():
    for s in [-1,1]:
        for i in range(24):
            x=s*(.38+i*.323)
            for k in range(4):
                slab((x,-8.5+k*8,-.12),(.314,7.99,.23),pick(['88502f','754628','995e3f','835736']))
        for x in [.35,7.91]:
            for y in range(-11,21,2):
                if x<1 and -10<y<19:continue
                rod((s*x,y,0),(s*x,y,.85),.11,leather)
                rod((s*x,y,.81),(s*x,y+2,.81),.075,'bf8250')
                for i in range(5):slab((s*x,y+2*i/5,.36),(.144,.39,.7),pick(['874a22','9c5633']))
        for k in range(17):
            y=-11+k*1.8
            rod((s*7.7,y,.2),(s*12.47,y-3.,-2.33),.095,'6c3823')
            rod((s*11.4,y-2.45,-1.82),(s*12.47,y-3.,-2.33),.21,'a1653b')
        for y in [-12,19]:
            for j in range(9):slab((s*4,y+.13*j,.16*j),(7.6,1.22,.19),leather)
            rod((s*4,y,0),(s*4,y,13),.32,'623523',12,.19)
            rod((s*4-4.1,y,11),(s*4+4.1,y,11),.18,leather)
            for t in range(12):
                z=11-.37*t
                slab((s*4,y-.6*sin(t*pi/12),z),(7.93,.115,.39),porphyry if t in [1,10] else 'f3dcab')
            for j in [-1,1]:
                rod((s*4,y,11),(s*4+3.45*j,y-6 if y>0 else y+6,.6),.036,'cda972')
    for j in range(67):slab((0,-11+.46*j,0),(1.6,.449,.052),pick(['ac7450','c19b69']))
    district('boarding')
def marches(fort):
    hills(['626550','777346','70754e'])
    slab((0,3,-.31),(20,38,.56),'a57541' if fort else '9a8b5a')
    if fort:skyline()
    for s in [-1,1]:
        for k in range(19):
            y=-14+k*2
            if fort:
                for h in range(8):
                    slab((s*10,y-.45*(h%2),h*.67),(3.1,1.97,.63),pick(['986842','a47050','784736']))
                slab((s*10,y,5.3),(3.22,.87,.88),stone)
                rod((s*8.15,y,0),(s*7.95,y+1.24,2.1),.115,'5f3d2c',5,.01)
            else:
                x=s*U(8.5,9.7)
                ell((x,y,-.4),(1.31,1.81,.71),'66653d')
                for j in range(22):
                    x=s*U(7.86,11.1)
                    rod((x,y,-.4),(x+U(-.46,.46),y+U(-.48,.46),U(.31,1.7)),.044,pick(['728341','b09047','778240']),3,.012)
                if k%4==0:
                    rod((s*9,y,0),(s*9,y,5.61),.106,'73442b')
                    slab((s*9,y,4.52),(1.87,.12,2.02),porphyry)
                    for j in range(6):rod((s*9,y-.11,4.55),(s*9+.7*cos(j*1.047),y-.11,4.55+.7*sin(j*1.047)),.05,gold)
    for x in range(-9,10,3):
        for j in range(6):
            rod((x+.48*j,20,0),(x+.48*j,20,U(1.7,2.3)),.19,pick(['50342b','77533d']),6,.1)
        if not fort:
            face([(x,21,0),(x+2,21,0),(x+1,21,2.75)],stone)
            for s in [-1,1]:
                face([(x+1,21,2.75),(x+1+s,21,0),(x+1+s,25,0),(x+1,25,2.75)],'c7ab82')
    district('perusia' if fort else 'philippi')
deck()
marches(True)
marches(False)
for s in [-1,1]:
    for j in range(17):
        x=s*U(58,74)
        y=j*12-36
        ell((x,y,-4),(U(14,22),19,U(7,22)),pick(['61694a','8a8155','755a41']),8,5)
        for k in range(2):
            h=U(1.7,6)
            slab((s*43,y+3*k,h*.45),(3,2.94,h),pick([stone,'b88d64']))
            slab((s*43,y+3*k,h),(3.13,3.02,.36),porphyry)
district('straits')
