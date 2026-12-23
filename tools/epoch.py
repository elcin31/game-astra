"""Small theatres, in metres. Only the current set is resident."""
from pathlib import Path
exec(Path(__file__).with_name('sculpt.py').read_text().split('catalog()')[0])
stone='dfc8a9';porphyry='842f29';grn='245448';blue='1e5974'
def pave(palette):
    slab((0,5,-.4),(21,34,.74),'624b40')
    for j in range(34):
        for i in range(-7,8):
            x=i*1.41+.7*(j%2)
            slab((x,-11.5+j,-.064),(1.392,.989,.118),pick(palette))
def pillar(x,y,nile=False):
    for h,w,d,c in [(0,.75,.19,stone),(.19,.62,.22,'ac7962'),(.41,.5,5.1,'d7bc91' if nile else 'efe3c9'),(5.5,.57,.24,brass),(5.73,.69,.32,stone)]:
        lathe(x,y,[(h,w,w),(h+d,w*(1.17 if h>5 else .93),w*(1.17 if h>5 else .93))],c,16)
    for h in [.69,1.,4.99,5.27]:
        lathe(x,y,[(h,.512,.512),(h+.12,.509,.509)],(blue if h>1 else grn) if nile else brass,16)
    slab((x,y,6.17),(1.58,1.58,.27),stone)
    if nile:
        for i in range(16):
            a=i*tau/16
            rod((x+.48*sin(a),y+.48*cos(a),5.24),(x+.79*sin(a),y+.79*cos(a),6.02),.12,pick([blue,grn,gold]),6,.04)
def palm(x,y,h):
    for j in range(16):
        z=j*h/16
        lathe(x,y,[(z,.23,.23),(z+.27,.31,.31),(z+h/16,.21,.21)],pick(['92623d','654332','946243']),9)
    for j in range(16):
        a=j*2.39
        d=U(1.7,3.8); top=U(.3,1.6)
        c=pick(['315939','557038','779347','415b36'])
        v=V((cos(a),sin(a),0));w=V((-sin(a),cos(a),0))
        def leaf(t):
            return V((x,y,h-3.*t*t+top*3.*t))+v*(d*t)
        for k in range(9):
            t=k/9
            p=leaf(t)
            q=leaf((k+1)/9)
            rod(p,q,.022,'978441',4)
            for s in [-1,1]:
                r=w*s*(.42*(1-t*t))+v*.36-V((0,0,.26))
                face([p,q,q+r,p+r-v*.025],c)
def jar(x,y,s):
    lathe(x,y,[(z*s,r*s,r*s) for z,r in [(0,.14),(.48,.28),(.61,.26),(.77,.12),(.83,.11),(.85,.16),(.9,.155)]],pick(['bf6c42','95452b','ec9953']))
    for i in [-1,1]:
        rod((x+i*.26*s,y,.49*s),(x+i*.22*s,y,.775*s),.029*s,'903c25')
        rod((x+i*.22*s,y,.775*s),(x+i*.09*s,y,.78*s),.03*s,'903c25')
def hills(c):
    for i in range(40):
        a=tau*i/40
        d=U(60,77)
        ell((d*cos(a),d*sin(a),-5),(19,18,U(9,24)),pick(c),8,5)
def skyline():
    for i in range(54):
        x=U(-46,12)
        y=U(25,49) if x>-16 else U(-24,43)
        h=U(4,13)
        slab((x,y,h/2-1),(5,5,h+2),pick([stone,'a57756','d1a26d','bf8959']))
        slab((x,y,h),(5.3,5.4,.36),pick([stone,porphyry]))
        for s in [-1,0,1]:
            slab((x+1.4*s,y-2.51,h-2),(.72,.15,1.4),'352c29')
def district(name):
    finish(name)
    export(name)
def alexandria():
    pave([stone,'edce97','dabb8c','dab891'])
    skyline()
    slab((-13,4,2),(4,33,8),stone)
    for i in range(8):
        y=-10+i*4.3
        pillar(-8.8,y,True)
        slab((-8.8,y,6.5),(2,4.32,.52),blue)
        slab((-8.8,y,6.86),(2.2,4.32,.19),gold)
        if i%2:palm(8.7,y,U(4,7))
        for k in range(3):jar(-8+U(-.42,.3),y+1+U(0,1.3),U(.76,1.26))
    for x in [-6.,6.]:
        for j in range(14):
            slab((x,21,j*.68),(8-j*.09,5-j*.065,.674),pick(['d4a976','deb586','ddb885']))
        for h,c in [(9.62,blue),(9.94,gold),(10.26,blue)]:
            slab((x,21,h),(7.5,5,.31),c)
        for i in [-1,1]:
            rod((x+i*1.9,18.3,0),(x+i*1.9,18.3,11.8),.12,leather)
            for j in range(8):
                t=11.4-.47*j
                slab((x+i*1.9,18.1+.08*sin(j),t),(1.12,.06,.5),blue if j!=6 else gold)
        slab((x,18,1),(2,2,2),stone)
        lathe(x,18,[(2,.92,.92),(8,.54,.54),(9,.01,.01)],'b6714b',4)
    slab((0,21,6.9),(5,5,.84),stone)
    slab((0,23,3),(4.1,.4,7),leather)
    # Pharos across the eastern harbour
    for z,r,h,n in [(-2,8,4,8),(2,5,14,4),(16,3.1,7,8),(23,1.94,4,16)]:
        lathe(31,35,[(z,r,r),(z+h,r*.81,r*.81)],'f1d7af',n)
        lathe(31,35,[(z+h-.42,r,r),(z+h,r,r)],'a65d3d',n)
        for j in range(1,h,2):slab((31,35-r*.88,z+j),(.47,.6,.86),'6b564e')
    lathe(31,35,[(27,1.9,1.9),(29,.1,.1)],gold,12)
    district('alexandria')
def senate():
    pave(['cfae92','d6b69a','e7ccac'])
    for s in [-1,1]:
        for n in range(4):
            x=s*(8.4+n*1.3)
            slab((x,4,n*.23),(1.35,27,.56+n*.46),stone)
            for j in range(4):
                slab((x,j*6-5,.44+n*.46),(.82,5.4,.32),leather)
                slab((x,j*6-5,.63+n*.46),(.78,5.33,.1),porphyry)
        for j in range(8):
            y=j*4.5-11
            pillar(s*13.8,y)
            slab((s*14.6,y,4.5),(.74,4.6,10),porphyry)
            slab((s*14.6,y,7.1),(1.6,4.6,.59),stone)
        for x in [-3.8,3.8]:
            slab((x,4.5,.008),(.2,31,.014),grn)
    for j in range(-3,6):
        slab((0,j*3.2,.009),(2.,2.,.018),porphyry,pi/4)
        slab((0,j*3.2,.02),(1.69,1.69,.019),'37232b',pi/4)
        for k in range(8):
            a=k*pi/4
            face([(0,3.2*j,.034),(.31*sin(a-.33),3.2*j+.31*cos(a-.33),.034),(.94*sin(a),3.2*j+.94*cos(a),.034),(.31*sin(a+.33),3.2*j+.31*cos(a+.33),.034)],gold)
    for y in [22,-13]:
        slab((0,y,5),(31,.9,11),porphyry)
        for j in range(-3,4):
            pillar(4*j,y+(-2 if y>0 else 2))
            slab((4*j,y,7),(4.05,5,1.42),stone)
            slab((4*j,y,6.6),(4.06,5.4,.19),brass)
        for x in [-10,-6,-2,2,6,10]:
            slab((x,y,3),(3.1,1.06,5.93),gold)
            slab((x,y,3),(2.91,1.12,5.75),grn)
    for j in range(4):
        slab((0,21,.14+j*.28),(15-j*.5,5.8-j*.76,.28),stone)
    slab((0,20,1.73),(4.8,1.22,1.4),'703326')
    slab((0,20,2.52),(5.2,1.44,.25),gold)
    district('curia')
alexandria()
senate()
def war(name):
    africa=name=='thapsus'
    hills(['b77f51','bf9767','e6ba87'] if africa else ['777451','8e8165','a19369'])
    slab((0,5,-.4),(137,134,.77),'cd9f60' if africa else '847639')
    for s in [-1,1]:
        for j in range(13):
            y=j*3.4-14
            x=s*U(11,17)
            if africa and j%2:palm(x,y,U(4,8))
            elif j%2==0:
                rod((x,y,0),(x+.5,y,3.8),.29,'47362a')
                for i in range(6):
                    ell((x+U(-1,1),y+U(-1,1),U(3,5)),(1.6,1.42,1.35),pick(['414e29','717b3a','41532c']),7,4)
            for i in range(7):
                x=s*U(7.7,10.6)
                ell((x,y+U(-1,1),0),(U(.1,.82),.57,U(.3,1.3)),pick(['8b6842','a38368','705b4b']),6,4)
        for y in range(-9,20,7):
            x=s*8
            rod((x,y,0),(x,y,4.14),.06,leather)
            rod((x-.82,y,4),(x+.82,y,4),.06,brass)
            slab((x,y,3.1),(1.4,.07,1.79),porphyry if africa else blue)
            slab((x,y-.05,3.18),(.6,.05,.6),gold,0)
            for k in range(3):jar(x+s*U(.1,.7),y+U(-.84,.77),U(.75,1.14))
    for j in range(24):
        x=j*2-24
        z=U(1.05,2.4)
        if africa:
            slab((x,22,z/2),(2.05,3,z),'bc9159')
            for k in range(5):rod((x+k*.39,22,z),(x+k*.39,21,z+1.52),.14,leather,6,.01)
        else:
            h=6 if j%6==0 else 4
            slab((x,22,h/2),(2.01,4,h),'a16a4a')
            for k in range(2):slab((x+k-.5,20.5,h+.3),(.61,1.,.72),stone)
    for i in range(610):
        x,y=U(-8,8),U(-12,22)
        ell((x,y,-.021),(.09,.083,.05),'766347',4,2)
    if not africa:skyline()
    district(name)
war('thapsus')
war('munda')
