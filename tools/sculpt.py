"""Blender 4.3: generate articulated meshes and the Rubicon valley in metres.
Local coordinates are east, south (toward Ariminum), up."""
import bpy, random, os
from mathutils import Vector, Matrix
from math import *
from random import uniform as U, choice as pick
random.seed(49)
bpy.ops.wm.read_factory_settings(use_empty=True)
V=Vector
root=os.path.abspath(os.path.join(os.path.dirname(__file__),'../art'))
def export(name):
    bpy.ops.export_scene.gltf(filepath=root+'/'+name+'.glb',export_materials='NONE',
        export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_animations=False)
    bpy.ops.wm.read_factory_settings(use_empty=True)
def rgb(c):
    if isinstance(c,str):return tuple((x/255)**2.2 for x in bytes.fromhex(c))
    return c
def tint(c,m):return tuple(min(1,v*m) for v in rgb(c))
verts=[]; faces=[]; colors=[]
def face(points,c):
    faces.append(tuple(range(len(verts),len(verts)+len(points))))
    verts.extend([V(p) for p in points])
    colors.extend([(*rgb(c),1)]*len(points))
def finish(name,anchor=(0,0,0),parent=None):
    data=bpy.data.meshes.new(name)
    data.from_pydata([v-V(anchor) for v in verts],[],faces)
    attr=data.color_attributes.new(name="Color",type='BYTE_COLOR',domain='POINT')
    attr.data.foreach_set("color",[x for color in colors for x in color])
    ob=bpy.data.objects.new(name,data)
    bpy.context.collection.objects.link(ob)
    ob.parent=parent
    ob.location=V(anchor)-(parent.matrix_world.translation if parent else V())
    ob.matrix_world=Matrix.Translation(anchor)
    verts.clear(); faces.clear(); colors.clear()
    bpy.context.view_layer.update()
    return ob
def join(a,b,c,loop=True,jitter=.06):
    for i in range(0 if loop else 1,len(a)):
        face([a[i-1],a[i],b[i],b[i-1]],tint(c,U(1-jitter,1+jitter)))
def lathe(x,y,rings,c,n=12):
    last=None
    for ring in rings:
        h,w,d,*off=ring
        row=[(x+w*cos(i*tau/n),y+d*sin(i*tau/n)+(off[0] if off else 0),h) for i in range(n)]
        if last:join(last,row,c)
        else:face(row[::-1],c)
        last=row
    face(row,c)
def ell(p,r,c,n=10,k=6):
    x,y,z=p;a,b,h=r
    lathe(x,y,[(z+h*sin(t),a*cos(t),b*cos(t)) for t in [pi*(i/k-.5)*.98 for i in range(k+1)]],c,n)
def rod(a,b,w,c,n=7,end=None):
    axis=V(b)-V(a)
    u=axis.orthogonal().normalized()
    v=axis.normalized().cross(u)
    angles=[i*tau/n for i in range(n)]
    def ring(p,r):return [V(p)+(cos(t)*u+sin(t)*v)*r for t in angles]
    lo=ring(a,w);hi=ring(b,w if end is None else end)
    join(lo,hi,c);face(lo[::-1],c);face(hi,c)
def slab(p,size,c,heading=0):
    a,b,h=V(size)*.5
    R=Matrix.Rotation(heading,3,'Z')
    lo,hi=[[V(p)+R@V((x,y,z)) for x,y in [(-a,-b),(a,-b),(a,b),(-a,b)]] for z in (-h,h)]
    join(lo,hi,c);face(lo[::-1],c);face(hi,c)
gold='edb75d'; brass='b77334'; trim='ffdb87'; leather='542d23'; iron='535459'; silver='afb0a4'; black='2b2222'
def soldier(kind):
    officer=kind=='tribune'; enemy=kind=='raider'; hero=kind=='lucius'
    red='9c1724' if not enemy else '244966'
    civil=kind in ['baker','delegate','citizen']
    skin={'lucius':'be835d','tribune':'b97c56','guard':'d29365','raider':'bf7b53','baker':'bc7956','delegate':'d49972','citizen':'ac6e47'}[kind]
    if civil:red={'baker':'9c673b','delegate':'ebd8b2','citizen':'56867b'}[kind]
    # Tunic, mail cuirass, doubled shoulder pieces and cingulum
    lathe(0,0,[(.64,.265,.196),(.69,.256,.183),(1.05,.17,.12)],red,20)
    lathe(0,0,[(.65,.266,.197),(.669,.264,.196)],brass,20)
    if civil:
        lathe(0,0,[(.62,.282,.217),(.86,.248,.197),(1.05,.186,.149),(1.16,.22,.172),(1.39,.245,.144),(1.46,.11,.11)],red,18)
        for t in range(13):
            a=t*tau/13
            rod((.274*cos(a),.21*sin(a),.64),(.18*cos(a),.14*sin(a),1.04),.026,tint(red,.85),5,.013)
        lathe(0,0,[(1.021,.213,.16),(1.078,.214,.167)],leather,18)
        if kind=='delegate':
            for j in range(5):rod((-.231,.121,1.426-j*.023),(.168,.131,1.149-j*.027),.052,tint(red,.83+j*.048),8)
            rod((-.244,.15,1.33),(.157,.173,1.032),.025,'772035',8)
        elif kind=='baker':
            slab((0,.19,.897),(.323,.021,.461),'e3cb9c')
            for j in range(4):slab((0,.203,.724+j*.017),(.315,.006,.007),'874720')
    else:
        lathe(0,0,[(.84,.224,.16),(1.07,.167,.129),(1.32,.236,.153),(1.425,.209,.118),(1.47,.112,.1)],brass if officer else iron,20)
        for i in range(22):
            t=tau*i/22
            def strip(h,r,s):return [(r*cos(t+j),s*sin(t+j),h) for j in [-.125,.125]]
            join(strip(.72+.016*cos(t*5),.265,.19),strip(.97,.2,.16),leather,False)
            join(strip(.736+.016*cos(t*5),.266,.191),strip(.753+.016*cos(t*5),.264,.19),gold,False)
        for h,c in [(1.0,brass),(1.023,leather),(1.074,gold)]:
            lathe(0,0,[(h,.19,.15),(h+.024,.188,.149)],c,16)
        slab((0,.15,1.05),(.115,.023,.074),gold)
        for s in [-1,1]:
            ell((s*.193,0,1.414),(.111,.162,.065),iron,10,4)
            rod((s*.18,.12,1.41),(s*.14,.16,1.34),.043,gold)
            rod((s*.18,.138,1.39),(s*.14,.165,1.341),.023,trim)
        rod((-.185,.104,1.42),(.18,.14,1.05),.036,leather,6)
        for i in range(11):
            a=i*pi/10
            ell((.196*cos(a),.155*sin(a),1.052),(.012,.012,.013),gold,5,3)
        for side in (-1,1):
            for i in range(3):
                rod((side*.065,.139,1.343-i*.033),(side*.154,.109,1.347-i*.043),.011,brass if officer else silver,6)
            rod((side*.196,-.134,1.39),(side*.103,-.154,1.08),.018,leather,6)
    rod((0,0,1.4),(0,0,1.58),.092,skin,10)
    if hero or officer:
        for i in range(3):ell((0,-.041,1.44+i*.023),(.25-i*.03,.168-i*.011,.054),red,16,4)
    body=finish('Body',(0,0,1))
    # Head, nose, jaw, cheeks, eyes, brows and bronze Montefortino-style helmet
    jaw=.092 if officer or kind=='baker' else (.079 if enemy else .083)
    lathe(0,0,[(1.485,jaw*.48,.042,.071),(1.502,jaw*.83,.067,.057),(1.538,jaw,.088,.035),(1.573,.098,.105,.019),(1.607,.111,.117,.012),(1.648,.109,.114,.011),(1.68,.112,.121,.011),(1.74,.102,.107),(1.782,.065,.066)],skin,18)
    lathe(0,.122,[(1.575,.019,.018),(1.59,.021,.032),(1.66,.011,.009)],skin,6)
    for s in [-1,1]:
        ell((s*.046,.118,1.628),(.022,.007,.009),tint(skin,.53),8,4)
        ell((s*.046,.122,1.627),(.017,.005,.005),'ebd0ab',8,3)
        ell((s*.044,.126,1.627),(.006,.004,.006),black,6,3)
        rod((s*.023,.122,1.607),(s*.058,.105,1.56),.003,tint(skin,.71),5)
        rod((s*.022,.128,1.643),(s*.076,.103,1.653),.007,black,5)
        ell((s*.104,0,1.6),(.023,.026,.046),skin,6,4)
    rod((-.027,.123,1.548),(.027,.123,1.548),.004,'73362d',5)
    if kind in ['raider','baker']:
        beard='4a3127'
        lathe(0,.067,[(1.472,.047,.049),(1.524,.083,.061),(1.544,.073,.051)],beard,12)
        for sign in (-1,1):
            rod((0,.132,1.562),(sign*.061,.106,1.533),.01,beard,6)
            rod((sign*.062,.078,1.51),(sign*.093,.052,1.605),.027,beard,7)
    if civil:
        hair='82736b' if kind=='delegate' else '3f2921'
        ell((0,-.013,1.721),(.12,.133,.097),hair,13,6)
        for j in range(13):
            a=j*tau/13
            ell((.095*cos(a),.106*sin(a),1.664+.042*sin(a)),(.032,.035,.057),hair,7,4)
    metal=gold if officer or hero else '998265'
    if not civil:
        lathe(0,0,[(1.664,.135,.152),(1.713,.132,.149),(1.777,.105,.119),(1.817,.06,.076),(1.83,.026,.026)],metal,18)
        for h,c in [(1.658,leather),(1.669,trim),(1.69,brass)]:
            lathe(0,0,[(h,.14,.16),(h+.011,.138,.159)],c,18)
        lathe(0,-.063,[(1.622,.133,.16),(1.655,.129,.135)],metal,14)
        for s in [-1,1]:
            rod((s*.112,.055,1.67),(s*.089,.073,1.52),.043,metal,6,.026)
            ell((s*.142,.052,1.629),(.01,.014,.014),trim,6,3)
        rod((0,0,1.811),(0,0,1.879),.032,brass)
        if hero or officer:
            for i in range(26):
                t=(i/25-.61)*2.1
                r=.34+.009*sin(2*i)
                a=(0,sin(t)*.18,1.69+cos(t)*.18)
                b=(0,sin(t)*r,1.69+cos(t)*r)
                rod(a,b,.025,pick([red,'801222','b52623']),5,.036)
                ell(a,(.034,.024,.021),gold,6,3)
    finish('Head',(0,0,1.49),body)
    if hero or officer:
        last=None
        for j in range(11):
            v=j/10
            row=[]
            for i in range(25):
                u=i/12-1
                row.append((u*(.212+.105*v),-.132-v*.171+.026*cos(u*17+v*1.1)+.056*u*u,1.463-v*(.92-.13*u*u+.035*sin(6*u))))
            if last:
                for i in range(1,len(row)):
                    face([row[i-1],row[i],last[i],last[i-1]],tint(gold if i in (2,23) or j==9 else red,.92+.31*cos(i*1.45)))
            last=row
        # Embroidered palmettes follow the folds in the mantle.
        def thread(u,v):
            return u*(.212+.105*v),-.142-v*.171+.026*cos(u*17+v*1.1)+.056*u*u,1.463-v*(.92-.13*u*u+.035*sin(6*u))
        for sign in (-1,1):
            for j in range(6):
                a=.27+j*.046
                face([thread(sign*.07,a+.088),thread(sign*(.75-j*.065),a),thread(sign*.158,a+.116)],gold)
            for i in range(16):
                u=sign*(i/16)
                rod(thread(u,.77),thread(u+sign*.063,.77),.004,trim,4)
        for j in range(10):
            rod(thread(0,.292+j*.035),thread(0,.33+j*.035),.014,gold,6)
        finish('Cloak',(0,-.14,1.46),body)
    for s,key in [(-1,'L'),(1,'R')]:
        x=s*.112
        rod((x,0,.829),(x,.017,.463),.106,skin,9,.074)
        thigh=finish('Thigh'+key,(x,0,.84),body)
        lathe(x,0,[(.085,.051,.056),(.32,.08,.08,-.012),(.46,.065,.067,.017),(.493,.059,.069,.015)],skin,9)
        lathe(x,0,[(.048,.069,.082),(.217,.068,.071)],leather,9)
        for h in [.095,.14,.196]:rod((x,0,h),(x,0,h+.016),.081,'92502d',9)
        ell((x,.046,.062),(.075,.143,.061),leather,10,4)
        lathe(x,.048,[(.003,.078,.147),(.031,.078,.147)],black,10)
        finish('Shin'+key,(x,.017,.466),thigh)
        x=s*.269
        rod((s*.235,0,1.392),(x,0,1.209),.092,red,9,.079)
        rod((x,0,1.221),(x,.006,1.07),.077,skin,9,.055)
        rod((x,0,1.22),(x,0,1.234),.083,gold,9)
        arm=finish('Arm'+key,(s*.23,0,1.399),body)
        if civil:
            rod((x,0,1.079),(x,.044,.85),.063,skin,8,.041)
            ell((x,.045,.821),(.049,.044,.072),skin,8,4)
            finish('Hand'+key,(x,.006,1.07),arm)
            continue
        rod((x,0,1.079),(x,.237,.996),.067,skin,8,.041)
        rod((x,.079,1.052),(x,.212,1.005),.068,leather,8,.053)
        rod((x,.2,1.009),(x,.22,1),.059,brass,8)
        ell((x,.26,1),(.063,.064,.071),skin,8,4)
        if s==1:
            rod((x,.26,.867),(x,.26,1.14),.026,leather)
            ell((x,.26,.89),(.053,.056,.043),brass,8,4)
            ell((x,.26,1.096),(.052,.09,.033),gold,8,4)
            for sign in (-1,1):
                X=x+sign*.012
                for d in (-1,1):
                    face([(X,.26,1.119),(x,.26+.039*d,1.12),(x,.26+.034*d,1.57),(X,.26,1.57)],silver if d==1 else 'e6d9c2')
                    face([(X,.26,1.57),(x,.26+.034*d,1.57),(x,.26,1.73)],silver)
        else:
            def shield(u,v):return (x+.311*u,.394-.128*u*u,1+.559*v)
            for k in range(28):
                a=tau*k/28;b=tau*(k+1)/28
                def rim(t,r):return shield(r*cos(t),r*sin(t))
                face([shield(0,0),rim(a,1),rim(b,1)],red)
                rod(rim(a,1),rim(b,1),.015,gold,5)
            ell((x,.399,1),(.107,.067,.114),brass,10,5)
            for d in [-1,1]:
                for j in range(4):
                    face([(x,.413,1+.036*j),(x+.24*d,.341,1+.08*j),(x+.087*d,.412,1+.048*j-.04)],trim)
            rod((x,.403,.57),(x,.403,1.43),.022,gold)
        finish('Hand'+key,(x,.006,1.07),arm)
    export(kind)
for k in ['guard','raider','lucius','tribune','delegate','citizen','baker']:soldier(k)
wood='71442b'; light='ab7140'; dark='4d3025'; linen='c99969'; wine='a22028'
def hill(x,y):
    side=max(0,abs(x)-12,abs(y-13)-31)
    bank=max(0,4-abs(y-16))
    return (-min(1,bank*.52) if bank else min(1,side*.116)*(.65+.4*sin(x/6+y/5)+.22*cos(x/3-y))*(min(30,side)*.48))
# terrain mosaic
for j in range(-42,73):
    for i in range(-52,52):
        def pt(x,y):return (x,y,hill(x,y))
        road=abs(i+.5+.48*sin(j*.26))<2.1+U(-.31,.31)
        meadow=sin(i*.46+j*.21)+cos(j*.37-i*.2)+U(-.52,.52)
        c='ba9164' if road or abs(j-15.5)<4.8 else ('72713b' if meadow<0 else '908144')
        face([pt(i,j),pt(i+1,j),pt(i+1,j+1),pt(i,j+1)],tint(c,U(.89,1.08)))
finish('Earth')
for i in range(1250):
    y=U(-17,42);x=U(-3.1,3.1)
    if abs(y-16)<4.5:continue
    a=U(.027,.123)
    b=a*U(.45,1.1)
    c=pick(['916742','a67c59','d5ae80','c29668'])
    for k in range(5):
        face([(x+a*cos(k*tau/5),y+b*sin(k*tau/5),.004),(x+a*cos((k+1)*tau/5),y+b*sin((k+1)*tau/5),.004),(x,y,.005+a*.19)],c)
    for k in range(10):U(0,1)
finish('Gravel')
for j in range(2):
    for i in range(32):
        t=tau*i/32
        x=sin(t)*(72+j*42);y=16+cos(t)*(72+j*42)
        h=U(9,24)+j*13
        lathe(x,y,[(-8,34,32),(h*.53,21,19,U(-4,4)),(h*.85,10,8,U(-6,6)),(h,.9,1,U(-6,6))],pick(['655d54','747165','6d6856','515353']),9)
finish('Apennines')
def tree(x,y,s,pine):
    z=hill(x,y)-.12
    def p(a,b,h):return x+a*s,y+b*s,z+h*s
    rod(p(0,0,0),p(.08,0,4.2),.192*s,dark,7,.074*s)
    if pine:
        for i in range(7):
            t=tau*i/7
            a,b=cos(t)*U(.8,1.65),sin(t)*U(.8,1.65)
            h=U(4.4,5.25)
            rod(p(0,0,U(2.2,3.75)),p(a,b,h),.106*s,wood,5,.042*s)
            ell(p(a,b,h),(1.6*s,1.46*s,.84*s),pick(['34452a','464f25','555922','63652c']),8,4)
        for i in range(14):
            a=i*tau/14
            ell(p(2.17*cos(a),2.17*sin(a),U(4.54,5.76)),(.96*s,.88*s,.63*s),pick(['556633','314329','7a803b']),6,3)
        ell(p(0,0,5.34),(2*s,1.94*s,1*s),'56602d',9,4)
    else:
        for i in range(8):
            a=i*tau/8
            ell(p(.35*cos(a),.35*sin(a),U(2.38,3.54)),(.34*s,.31*s,1.36*s),pick(['374925','2b3f24','455530']),5,3)
        lathe(x,y,[(z+h*s,r*s,r*s) for h,r in [(1,.21),(1.6,.6),(3,.54),(4,.43),(5.4,.2),(6,.01)]],pick(['203326','2e422e','384929']),9)
for i in range(160):
    x=pick([-1,1])*U(13.5,46);y=U(-22,56)
    if abs(y-16)<4.7:continue
    size=U(.58,1.69)
    if abs(x)>23 or y>41:
        z=hill(x,y)-.12
        if i%4==0:
            rod((x,y,z),(x,y,z+size*5),.14*size,wood,5)
            ell((x,y,z+5.25*size),(2.87*size,2.77*size,1.08*size),pick(['42502a','51562e','646739']),8,4)
        else:
            lathe(x,y,[(z,.12,.12),(z+1.6*size,.68*size,.62*size),(z+4.1*size,.48*size,.45*size),(z+6.1*size,.035,.035)],pick(['2c4128','364928','424d2d']),6)
    else:tree(x,y,size,i%4==0)
for s in [-1,1]:
    for j in [8,22,32,39,47,51]:
        tree(s*U(6.6,10),j,U(.86,1.33),j in [8,32])
finish('Grove')
for s in (-1,1):
    for i in range(190):
        x=U(-36,36);y=16+s*U(3.35,4.47)
        if abs(x)<2:continue
        d=U(.16,.76)
        ell((x,y,hill(x,y)-.09),(d,d*.84,d*.56),pick(['928064','62584a','ae977a']),6,3)
finish('Shore')
# timber footbridge
for i in range(34):
    y=11.46+i*.275
    slab((0,y,.033),(U(3.44,3.58),.269,.116),pick([light,'996035','895c39','925836']),U(-.004,.004))
for s in [-1,1]:
    for y in range(12,21,2):
        rod((s*1.63,y,-1.3),(s*1.63,y,1.12),.11,wood)
        for h in [.66,.77,.89]:rod((s*1.63,y,h),(s*1.63,y,h+.058),.122,linen)
    for h in [.46,.91]:rod((s*1.64,11.56,h),(s*1.64,20.44,h),.073,light)
finish('Pons')
def tent(x,y,s):
    for sy in (-1,1):
        for sx in (-1,1):
            rod((x+sx*1.72,y+sy*2.08,.88),(x+sx*2.23,y+sy*2.56,.09),.016,linen,5)
            rod((x+sx*2.23,y+sy*2.56,0),(x+sx*2.23,y+sy*2.56,.19),.04,wood,5)
    for i in range(6):
        a=y-2.1+i*.7;b=a+.7
        for sign in [-1,1]:
            c=pick(['b37948','ca915a','d4a36a','b58154'])
            X=x+sign*1.79
            face([(X,a,0),(X,b,0),(X,b,.84),(X,a,.84)],c)
            face([(X,a,.84),(X,b,.84),(x,b,2.38),(x,a,2.38)],c)
            rod((X,a,.84),(x,a,2.38),.018,wood,4)
    for sign in [-1,1]:
        t=y+sign*2.1
        face([(x-1.79,t,0),(x+1.79,t,0),(x+1.79,t,.84),(x,t,2.38),(x-1.79,t,.84)],linen)
    for X in [x-1.79,x,x+1.79]:
        rod((X,y-2.22,2.4 if X==x else .84),(X,y+2.22,2.4 if X==x else .84),.048,wood)
    # open awning
    X=x-s*1.8
    face([(X,y-1.03,0),(X,y+1.03,0),(X,y,.99)],black)
    for d in [-1,1]:
        rod((X-s*1.01,y+d*1.25,0),(X-s*1.01,y+d*1.25,1.53),.046,wood)
    face([(X-s*1.01,y-1.25,1.53),(X-s*1.01,y+1.25,1.53),(x-s*.64,y+1.25,1.92),(x-s*.64,y-1.25,1.92)],wine)
for s in [-1,1]:
    for y in [-13,-6,1,7]:
        tent(s*7,y,s)
    for i in range(66):
        x=s*(2.63+i*.245)
        h=U(1.47,1.92)
        lathe(x,10.45,[(-.1,.135,.12),(h,.13,.12),(h+.29,.016,.018)],pick([wood,dark,light]),6)
    for z in [.51,1.34]:rod((s*2.42,10.24,z),(s*18,10.24,z),.083,wood)
finish('Castrum')
def flag(x,y,h):
    rod((x,y,0),(x,y,h+.55),.054,wood)
    rod((x-.74,y,h),(x+.74,y,h),.042,gold)
    rod((x,y,h+.34),(x,y,h+.79),.108,trim,6,.001)
    for i in range(12):
        def P(n,v):return (x+(n-6)*.102,y-.093+.043*sin(n*1.13+v),h-v)
        for a,b,c in [(0,.085,gold),(.085,1.43,wine),(1.43,1.5,gold),(1.5,U(1.54,1.73),brass)]:
            face([P(i,a),P(i+1,a),P(i+1,b),P(i,b)],c)
    for s in [-1,1]:
        for j in range(4):
            face([(x,y-.16,h-.61-j*.055),(x+s*(.54-j*.054),y-.16,h-.32-j*.122),(x+s*.21,y-.16,h-.66-j*.085)],trim)
    for a,b in [(-.32,-.12),(-.12,-.32),(.03,.03),(.18,.18),(.33,.33)]:
        rod((x+a,y-.16,h-1.03),(x+b,y-.16,h-1.29),.021,trim,5)
for s in [-1,1]:
    for j in [-9,-3,4,10,37]:flag(s*(2.49 if j==10 else 3.5),j,4.6 if j==10 else 3.74)
finish('Vexilla')
for s in [-1,1]:
    for j in [-10,-2,4,24,36]:
        for i in range(4):
            x=s*U(4.44,5.51);y=j+i*.49
            h=U(.5,.91)
            lathe(x,y,[(.01,.14,.14),(.35*h,.22,.22),(.68*h,.18,.18),(.79*h,.08,.08),(h,.08,.08),(h+.034,.11,.11)],pick(['bd6438','c08756','955133']),10)
            for d in [-1,1]:rod((x+d*.172,y,h*.61),(x+d*.094,y,h*.93),.026,wood)
for s in [-1,1]:
    for j in [-4,6,26]:
        for i in range(9):
            t=i*tau/9
            ell((s*3.4+.49*cos(t),j+.49*sin(t),.082),(.188,.17,.15),'625549',6,3)
            rod((s*3.4+.31*cos(t),j+.31*sin(t),.07),(s*3.4,j,.44),.06,dark)
finish('Hearth')
# Roadside sanctuary, villas, plaster and tile roof
for i in range(33):
    x=U(-26,26);y=U(45,64)
    h=hill(x,y)+U(2,5)
    slab((x,y,h/2),(5,4,h),pick(['e2be94','cfab81','c28d61']))
    for s in [-1,1]:
        face([(x-2.82,y+s*2.43,h),(x+2.82,y+s*2.43,h),(x+2.82,y,h+1.34),(x-2.82,y,h+1.34)],'a34c32')
        slab((x+s*1.31,y-2.02,h-.95),(.64,.07,1.1),dark)
for step in range(4):slab((0,47,step*.24),(12-step*.49,9-step*.49,.26),'dfbd91')
for i in range(6):
    x=(i-2.5)*1.8
    rod((x,43,.76),(x,43,6.7),.429,'ead1a3',14,.34)
    for z in [1.1,6.64]:slab((x,43,z),(1,.33+ .67,.28),'ffe2b7')
slab((0,43,7.14),(11.64,1,.71),'ceab7c')
face([(-6,42.4,7.44),(6,42.4,7.44),(0,42.4,9.74)],'edca9e')
for d in [-1,1]:
    rod((6*d,42.37,7.42),(0,42.37,9.74),.193,'faf0c8',5)
finish('Ariminum')
# blade cluster for MultiMesh
for i in range(26):
    x=U(-.43,.43);y=U(-.39,.39);h=U(.13,.5)
    face([(x-.026,y,0),(x+.026,y+.014,0),(x+U(-.12,.13),y+U(-.14,.14),h)],pick(['af9e42','797a36','777337','d4ad55','a4a345']))
finish('Tuft')
export('valley')
# Ariminum. A compact, fictional reconstruction of a late-Republican forum.
stone='c9af84'; pale='ecd5ac'; terra='aa4f34'
def column(x,y,z,h,r):
    lathe(x,y,[(z,r*1.35,r*1.35),(z+.18,r*1.25,r*1.25),(z+.26,r,r),(z+h-.33,r*.84,r*.84),(z+h-.19,r*1.27,r*1.27),(z+h,r*1.27,r*1.27)],pale,14)
    for t in range(10):
        a=t*tau/10
        rod((x+cos(a)*r,y+sin(a)*r,z+.32),(x+cos(a)*r*.85,y+sin(a)*r*.85,z+h-.33),.028,stone,4)
    slab((x,y,z+h),(.98,.98,.12),pale)
    for q in [.26,h-.31]:
        rod((x,y,z+q),(x,y,z+q+.049),r*1.18,brass,14)
def amphora(x,y,z,c):
    lathe(x,y,[(z,.15,.15),(z+.39,.255,.255),(z+.58,.19,.19),(z+.67,.091,.091),(z+.77,.085,.085),(z+.81,.12,.12)],c,12)
    rod((x,y,z+.804),(x,y,z+.815),.089,black,12)
    for d in [-1,1]:
        rod((x+d*.192,y,z+.54),(x+d*.13,y,z+.74),.027,c)
        rod((x+d*.13,y,z+.74),(x+d*.085,y,z+.73),.023,c)
for j in range(-22,36):
    for i in range(-20,21):
        x=i*1.18+.59*(j%2)
        y=j*.88
        face([(x-.586,y-.437,0),(x+.586,y-.437,0),(x+.586,y+.437,0),(x-.586,y+.437,0)],tint('968363' if abs(x)>6 else 'b69a76',U(.89,1.08)))
        for k in range(4):U(0,1)
slab((0,0,-.17),(55,68,.22),'665043')
finish('Pavement')
for d in (-1,1):
    for i in range(7):
        y=-13+i*5.67
        x=15.5*d
        h=pick([6.7,7.2,8.3,9.3])
        slab((x,y,h*.5),(5.5,5.63,h),pick(['d49256','d1a26d','c47253','e7c89c','d8ac78']))
        slab((x,y,.78),(5.56,5.67,1.56),pick(['a24b38','7e4835','88442d']))
        for ht in [1.53,4.27,h-.25]:
            slab((x,y,ht),(5.95,5.74,.19),pale)
        # Roof ridges, ceramic imbrices, wooden shutters, lintels
        for sign in (-1,1):
            X=x+sign*3.23
            face([(X,y-2.95,h),(X,y+2.95,h),(x,y+2.95,h+1.12),(x,y-2.95,h+1.12)],terra)
            for k in range(20):
                Y=y-2.87+k*.302
                rod((X,Y,h),(x,Y,h+1.13),.082,'b86841',6)
        for z in [1.4,5.49]:
            for sy in (-1,1):
                X=x-2.78*d;Y=y+sy*1.25
                slab((X,Y,z),(.15,1.49,2.77 if z<2 else 1.68),dark)
                slab((X-.19*d,Y,z+(1.44 if z<2 else .93)),(.52,1.86,.22),light)
                for a in [-1,1]:
                    slab((X-.06*d,Y+a*.86,z),(.27,.21,2.8 if z<2 else 1.71),wood)
                if z>2:
                    for m in range(5):slab((X-.08*d,Y-.56+m*.26,z),(.16,.18,1.36),pick([wood,light]))
        if i%2==0:
            slab((d*12.1,y,4.42),(1.44,4.5,.23),wood)
            for j in range(15):rod((d*11.39,y-2.2+.31*j,4.51),(d*11.39,y-2.2+.31*j,5.36),.047,wood,5)
            slab((d*11.4,y,5.4),(.151,4.59,.138),wood)
        column(d*10.47,y-2.6,0,3.54,.285)
        column(d*10.47,y+.19,0,3.54,.285)
    slab((11.79*d,3,3.72),(3.36,40,.34),stone)
    slab((11.79*d,3,3.96),(3.62,40,.15),terra)
finish('Porticus')
for i in range(9):
    slab((0,23, .102+i*.205),(15.7-.41*i,12-.47*i,.211),stone)
for x in [-5,-3,-1,1,3,5]:
    column(x,19.65,1.845,6.6,.41)
for d in [-1,1]:
    for j in range(4):column(d*5,21.64+j*2,1.845,6.6,.41)
    tree(d*9.15,18,1.61,False)
    tree(d*8,22,1.94,True)
slab((0,24,5.12),(9.42,5,6.74),stone)
slab((0,21.43,4.55),(3.26,.24,5.52),dark)
for i in range(6):
    for j in range(7):
        ell((-1.34+.53*i,21.28,2.21+j*.77),(.077,.061,.077),gold,6,3)
for h,c,w in [(8.54,pale,11.86),(8.88,terra,11.68),(9.14,pale,12.02),(9.32,stone,12.37)]:
    slab((0,24,h),(w,10.36,.27),c)
for i in range(18):slab((i*.65-5.48,18.75,8.88),(.197,.2,.39),pale)
face([(-6.19,18.83,9.42),(6.19,18.83,9.42),(0,18.83,11.97)],'923e27')
for s in [-1,1]:
    rod((s*6.37,18.73,9.38),(0,18.73,12),.217,pale,6)
    face([(s*6.37,18.74,9.38),(s*6.37,29.3,9.38),(0,29.3,12),(0,18.74,12)],terra)
    for j in range(7):
        face([(0,18.7,10.3),(s*3.19,18.7,9.77),(s*(3-j*.36),18.7,9.8+j*.143)],brass)
    for i in range(10):
        a=i*.19
        rod((s*(1.9+a),18.68,9.59),(s*(2.44+a*.34),18.68,10.37-.27*a),.095,gold,5)
ell((0,18.59,10.56),(.746,.22,.746),gold,16,6)
finish('Aedes')
for d in [-1,1]:
    for j in range(3):
        x=d*8.81;y=j*8-5.19
        for side in (-1,1):
            for v in [-1,1]:
                rod((x+side*1.08,y+v*1.99,0),(x+side*1.08,y+v*1.99,2.76),.066,wood)
        for i in range(10):
            a=y-2.25+i*.45
            c=pale if i%2 else pick(['932923','94321c']) if d<0 else '375952'
            face([(x-1.42,a,2.53),(x-1.42,a+.45,2.53),(x+1.42,a+.45,2.94),(x+1.42,a,2.94)],c)
            X=x-d*1.42;Z=2.53 if d>0 else 2.94
            face([(X,a,Z),(X,a+.45,Z),(X,a+.45,Z-.22),(X,a+.22,Z-.322),(X,a,Z-.22)],c)
        for i in range(5):slab((x-.6*d,y,.62+.071*i),(.88,3.81,.062),wood)
        for v in [-1,1]:slab((x-.6*d,y+v*1.69,.41),(.31,.18,.82),dark)
        if j==1 or j==0:
            for a in range(3):
                for b in range(11):
                    ell((x-d*.86+a*.25,y-1.6+b*.315,.99+U(0,.067)),(.155,.142,.094),pick(['c17d3b','e9b869'] if j==1 else ['8c331d','b4511f','688133']),7,4)
        else:
            for a in range(6):amphora(x-.62*d,y-1.6+a*.627,.95,pick([terra,linen]))
        for i in range(3):amphora(x-1.04*d,y-2.68+i*.061,0,pick([terra,linen]))
finish('Macellum')
# Back street and small stone fountain
for i in range(-3,4):
    slab((i*5.6,-16,3),(5.59,4,6),pick([pale,stone,linen]))
    slab((i*5.6,-16,6.11),(5.7,4.64,.42),terra)
    slab((i*5.6,-13.93,1.72),(2.36,.24,3.45),dark)
    column(i*5.6+2.6,-13,0,5.7,.37)
lathe(0,3,[(.01,2.21,2.21),(.31,2,2),(.56,2,2),(.62,2.09,2.09)],stone,16)
rod((0,3,.62),(0,3,.641),1.85,'438c8a',16)
lathe(0,3,[(.63,.66,.66),(.86,.61,.61),(1.51,.27,.27),(1.83,.89,.89),(1.96,.97,.97)],pale,14)
rod((0,3,1.96),(0,3,1.98),.82,'5fada6',16)
ell((0,3,2.12),(.26,.26,.26),gold,10,5)
finish('Fons')
export('forum')
# The bridge outside Corfinium. Reuse the valley's ground, woods and riverbank.
for i in range(-19,20):
    y=34.3+.32*sin(i*1.7)
    if abs(i)<2:continue
    for level in range(10):
        x=i*1.42+.2*(level%2)
        slab((x,y,level*.46+.22),(1.412,1.44,.456),tint('ad9e88',U(.68,1.12)))
    slab((i*1.42,y,4.76),(1.44,1.81,.32),stone)
    slab((i*1.42,y,5.25),(.69,1.7,.76),stone)
for s in (-1,1):
    for x in [s*4.3,s*16.5]:
        slab((x,33,3.8),(4,5.5,7.6),'9a8873')
        for z in [1.32,4.86,7.48]:slab((x,33,z),(4.33,5.9,.26),pale)
        for i in range(-1,2):
            slab((x+i*1.14,30.23,6.45),(.33,.1,.91),black)
            slab((x+i*1.5,30.2,8),(.81,1.08,.88),stone)
        for j in range(4):slab((x-s*2.,31.46+j*1.23,7.95),(.71,.74,.85),stone)
    for i in range(12):
        x=U(1.65,22)*s
        y=U(40,54)
        h=U(5,11)
        slab((x,y,h*.5),(4.1,3.4,h),pick([stone,pale,linen]))
        for side in (-1,1):
            face([(x+side*2.35,y-1.91,h),(x+side*2.35,y+1.91,h),(x,y+1.91,h+1.26),(x,y-1.91,h+1.26)],terra)
    for j in range(36):
        x=U(3.84,11.67)*s;y=U(-12,10)
        rod((x-.48,y,0),(x+.48,y,1.07),.085,wood,6,.035)
        rod((x+.48,y,0),(x-.48,y,1.07),.085,wood,6,.035)
        rod((x,y-.62,.54),(x,y+.62,.54),.083,wood,6)
    for y in [-7,-2,7]:flag(s*3.26,y,3.66)
    for j in [5,23,29]:tree(s*U(6.7,10),j,U(.72,1.33),True)
slab((0,32.85,5.67),(5.15,3.2,2.14),stone)
for x in [-1,0,1]:slab((x*1.47,31.54,7.01),(.75,.85,.82),stone)
for x in range(-12,13):
    rod((x*.173,31.79,4.62),(x*.173,31.79,3.51),.064,dark,5,.018)
finish('Ramparts')
# Deck with lifted timbers and abandoned tools
for j in range(36):
    y=11.35+j*.264
    slab((0,y,.031),(3.44,.256,.11),pick(['865330','ad7548','885e40']),U(-.008,.008))
for s in [-1,1]:
    for y in [12,16,20]:
        slab((s*1.68,y,-.55),(.39,.8,1.89),stone)
        slab((s*1.68,y,.42),(.49,.91,.17),pale)
    for i in range(4):
        slab((s*(1.46-i*.053),15+i*.06,.162+i*.072),(.27,5.3,.064),light,s*.057)
    rod((s*1.59,11.23,-.14),(s*1.59,20.86,-.14),.185,dark,8)
    for i in range(26):
        a,b=U(2.4,6.7),U(20.8,24)
        slab((a*s,b,.135),(.4,2.7,.2),pick([wood,light,dark]),U(-1.3,1.3))
finish('Crossing')
export('corfinium')
rod((0,0,-.96),(0,0,.39),.023,wood)
rod((0,0,.38),(0,0,.53),.036,brass,7,.027)
rod((0,0,.52),(0,0,1.12),.013,iron)
rod((0,0,1.1),(0,0,1.24),.029,silver,4,.002)
finish('Pilum')
export('pilum')
# Brundisium, improvised fighting platforms on merchant hulls.
def hull(t,h,r):
    a=cos(t);b=sin(t)
    return 2.13*a*r,7.44*b*r,h+1.23*b**8
for z1,z2,r1,r2,c in [(-1.3,-.24,.5,.88,dark),(-.24,.85,.88,1,wood),(.85,1.04,1,1.012,'832128'),(1.04,1.17,1.012,1.015,gold),(1.17,1.57,1.015,1.018,light),(1.57,1.7,1.018,1.022,dark)]:
    join([hull(j*tau/44,z1,r1) for j in range(44)],[hull(j*tau/44,z2,r2) for j in range(44)],c)
for i in range(-19,20):
    y=i*.363
    w=sqrt(1-(y/7.44)**2)
    slab((0,y,1.195+1.23*(y/7.44)**8),(4.26*w,.355,.11),pick([light,'ae8050','b07e4d']))
for d in [-1,1]:
    for j in range(-6,7):
        y=j*.88
        x=2.19*d*sqrt(1-(y/7.44)**2)
        rod((x,y,.24),(x,y,1.71),.079,dark,5)
        ell((x,y,1.39),(.076,.29,.29),pick([wine,'7f2323','9b392a']),8,4)
        ell((x+d*.07,y,1.39),(.092,.083,.086),gold,7,3)
    for k in range(4):
        rod((d*.96,-.3+k*.68,1.19),(d*.91,-.32+k*.68,4.14),.09,wood,6)
    for h in [2.4,3.8]:
        slab((0,.63,h),(2.17,2.52,.144),wood)
        for t in [-.81,-.24,.32,.88,1.46,2.]:
            slab((d*1.04,t,h+.38),(.12,.48,.68),light)
        rod((d*1.08,-.95,h+.01),(d*1.08,2.21,h+.03),.128,dark)
        rod((d*1.08,-.95,h+.71),(d*1.08,2.21,h+.71),.068,brass)
    rod((0,2.46,6.23),(d*1.86,-2.16,1.34),.026,linen)
    rod((0,2.46,6.23),(d*1.41,4.36,1.46),.026,linen)
    rod((0,2.46,6.23),(d*1.47,-3.23,1.37),.026,linen)
    rod((0,-7.2,2),(d*.49,-7.96,3.4),.121,wood)
    rod((d*.49,-7.96,3.4),(0,-7.25,4.),.108,gold)
    rod((d*1.68,-4.73,1.52),(d*2.08,-6.53,-.42),.096,dark)
    rod((d*2.08,-6.53,-.47),(d*2.27,-7.26,-1.),.181,light)
    for j in range(3):
        ell((d*.69,-2.84+j*.67,1.71),(.19,.178,.42),wine,7,4)
        ell((d*.69,-2.84+j*.67,2.173),(.136,.134,.167),gold,8,4)
rod((0,2.44,1.21),(0,2.44,6.61),.138,dark,8,.054)
rod((-2.54,2.44,5.51),(2.54,2.44,5.51),.064,wood)
rod((-2.45,2.44,5.43),(2.45,2.44,5.43),.17,linen,10)
for x in [-2,-1,0,1,2]:rod((x,2.44,5.4),(x+.07,2.44,5.4),.19,dark)
for j in range(8):
    y=2.48-j*.46
    face([(0,y,6.46),(.09*sin(j),y-.47,6.42),(.09*sin(j),y-.47,5.87+j*.056),(0,y,5.81+j*.056)],wine)
rod((0,5.1,1.29),(0,7.61,3.24),.176,dark)
rod((0,7.61,3.24),(0,8.64,3.84),.122,gold,6,.046)
finish('Navis')
for d in [-1,1]:
    for j in range(-6,7):
        y=j*.72-.68
        rod((1.3*d,y,1.54),(3.43*d,y-.56,-.11),.043,wood,5)
        rod((3.43*d,y-.56,-.11),(3.86*d,y-.67,-.38),.117,light,4)
finish('Oars')
export('navis')
for i in range(18):
    x=i*.661-5.62
    slab((x,0,.273),(.644,6.29,.49),pick([wood,light,dark]))
    if i%2==0:
        rod((x,-2.77,.25),(x,-2.77,1.77),.082,dark)
        rod((x,2.77,.25),(x,2.77,1.77),.082,dark)
for d in [-1,1]:
    for j in range(6):
        rod((-5.93,d*2.77,.68+j*.173),(5.93,d*2.77,.68+j*.173),.076,linen,5)
    for s in [-1,1]:rod((s*1.34,d*1.34,.4),(s*1.31,d*1.31,5.48),.143,wood)
    for h in [2.34,4.54]:
        slab((0,0,h),(3.48,3.48,.24),dark)
        slab((0,d*1.57,h+.48),(3.38,.22,.85),light)
        slab((d*1.57,0,h+.48),(.22,3.38,.85),wood)
        rod((d*1.57,-1.47,h+.17),(d*1.57,1.47,h+1.67),.081,dark)
flag(0,0,7.6)
finish('Pontoon')
export('pontoon')
for d in [-1,1]:
    for j in range(-2,14):
        y=j*8
        x=d*(43.+6.*sin(j*.5))
        slab((x,y,.11),(11.74,8.28,3.21),stone)
        for i in range(3):
            X=x+d*U(2,12)
            Y=y+U(-3.3,3.3)
            h=U(4.5,11.6)
            slab((X,Y,h*.46),(8,6,h*1.08),pick(['d4b68c','c29969','e3bb85','bb7b55']))
            for sign in [-1,1]:
                face([(X-4.34,Y+sign*3.47,h),(X+4.34,Y+sign*3.47,h),(X+4.34,Y,h+1.75),(X-4.34,Y,h+1.75)],terra)
                slab((X-d*4.05,Y+sign*1.32,h-1.42),(.14,.79,1.61),dark)
        if j%3==0:
            rod((x-d*3,y,1),(x-d*3,y,13),2.7,pale,10,1.67)
            rod((x-d*3,y,13),(x-d*3,y,13.97),2.44,terra,10)
            rod((x-d*3,y,13.97),(x-d*3,y,15.46),1.87,pale,10)
            rod((x-d*3,y,15.46),(x-d*3,y,17.1),2.,terra,10,.12)
    for j in range(19):
        x=U(64,123)*d
        y=j*12-18
        lathe(x,y,[(-1,34,32),(11,19,24),(U(14,32),7,8)],pick(['756a51','485640','61674a']),8)
finish('Port')
export('port')
# Compact distant silhouettes. One draw each.
for kind,c in [('legion',wine),('blue','244966'),('local','b7936c')]:
    civ=kind=='local'
    for d in (-1,1):
        rod((d*.106,-d*.067,.04),(d*.112,0,.81),.063,'b68159',6,.093)
        rod((d*.106,-d*.067,.04),(d*.108,-d*.047,.19),.076,leather,6)
        rod((d*.218,0,1.39),(d*.29,.031,1.09),.087,c,6)
        rod((d*.29,.031,1.09),(d*.278,.22,.93),.061,'b68159',6)
    lathe(0,0,[(.62,.26,.192),(.96,.174,.151),(1.36,.26,.167),(1.448,.135,.11)],c if civ else iron,8)
    lathe(0,0,[(.65,.27,.198),(.88,.211,.162)],c,8)
    ell((0,0,1.623),(.117,.139,.149),'be8864',8,4)
    ell((0,0,1.719),(.148,.159,.103),dark if civ else brass,8,4)
    if not civ:
        ell((-.268,.281,.98),(.29,.089,.51),c,9,6)
        rod((-.268,.38,.54),(-.268,.38,1.421),.022,gold,5)
        rod((.27,.21,.9),(.33,.31,1.63),.028,silver,5)
    finish(kind)
export('distant')
# Spruce, deciduous oak and understory for the forest load test.
rod((0,0,-.3),(0,0,10.2),.277,dark,7,.074)
for j in range(7):
    z=1.2+j*1.17
    r=2.3-j*.227
    lathe(0,0,[(z+.35,r*.48,r*.48),(z,r,r),(z+1.83,r*.51,r*.48),(z+3,.016,.016)],pick(['203326','223a2a','30462b','425530']),9)
finish('Spruce')
rod((0,0,-.32),(.11,0,6.45),.4,dark,7,.128)
for j in range(7):
    a=j*tau/7
    p=V((2.44*sin(a),2.44*cos(a),U(4.44,7.27)))
    rod((0,0,2.38),p,.17,dark,5,.084)
    ell(p,(2.21,2.31,1.61),pick(['3b4e23','556226','576328']),6,3)
finish('Oak')
for j in range(12):
    a=j*tau/12
    x=cos(a);y=sin(a)
    face([(.03*y,-.03*x,0),(.48*x+.09*y,.48*y-.09*x,.41),(.68*x,.68*y,.29),(.48*x-.09*y,.48*y+.09*x,.41)],pick(['6e7436','9a933f','5f692d']))
finish('Fern')
export('forest')
# Republican Forum, facing the slope of the Capitol. Condensed set, no imperial arches.
for i in range(-19,20):
    for j in range(-21,32):
        x=i*1.12+.56*(j%2)
        y=j*1.19
        face([(x-.554,y-.587,0),(x+.554,y-.587,0),(x+.554,y+.587,0),(x-.554,y+.587,0)],tint('b3a083' if abs(x)<10 else 'a68c68',U(.8,1.08)))
slab((0,0,-.18),(49,72,.25),dark)
finish('Comitium')
# Tabularium substructure and arcade
slab((0,35,6.6),(77,9,13.2),'83705c')
for i in range(-9,10):
    x=4.04*i
    slab((x,30.43,8.27),(3.36,.26,6.61),'473b34')
    slab((x,30.67,2.2),(3.72,1.34,4.41),stone)
    column(x-1.92,29.88,4.21,6.22,.47)
    for j in range(13):
        def arch(k,r):
            t=pi*k/13
            return x+r*cos(t),29.97,9.74+r*sin(t)
        face([arch(j,1.48),arch(j,1.89),arch(j+1,1.89),arch(j+1,1.48)],tint(pale,U(.82,1.1)))
for z in [4.3,12.12,12.49,13.32]:slab((0,30.26,z),(77,1.52,.23),pale)
for j in range(26):
    x=U(-49,48);y=U(35,47);h=U(15,24)
    slab((x,y,h/2),(7.36,5,h),pick([stone,linen,pale,'bc7852']))
    for s in [-1,1]:
        face([(x-4,y+s*2.7,h),(x+4,y+s*2.7,h),(x+4,y,h+1.67),(x-4,y,h+1.67)],terra)
        slab((x+s*1.63,y-2.53,h-1.6),(.98,.17,1.93),wood)
finish('Tabularium')
# Republican basilicas, painted plaster and tile roofline
for side in [-1,1]:
    X=side*16.1
    slab((X,0,4.76),(7.41,47,9.52),pick([stone,'c59668']))
    slab((X,0,1.24),(7.58,47,2.49),'873f32')
    for j in range(-7,8):
        y=j*3.1
        slab((X-3.8*side,y,2.11),(.14,1.69,4.18),dark)
        slab((X-3.8*side,y,7.23),(.23,1.69,3.54),wood)
        column(side*10.61,y-1.48,0,5.16,.393)
        column(side*11.41,y-1.48,5.66,3.38,.29)
        if j%3==0:
            x=side*10.17
            face([(x,y-2.34,8.96),(x,y-.62,8.96),(x,y-.62,3.65),(x,y-1.48,3.08),(x,y-2.34,3.65)],wine)
            for k in range(9):
                a=k*tau/9
                face([(x-.1*side,y-1.48,5.8),(x-.1*side,y-1.48+.65*cos(a),5.8+.65*sin(a)),(x-.1*side,y-1.48+.42*cos(a+.35),5.8+.42*sin(a+.35))],trim)
    for z,col in [(5.33,stone),(5.64,pale),(9.25,stone),(9.52,pale)]:
        slab((X-4.3*side,0,z),(3.6,47,.28),col)
    for d in [-1,1]:
        face([(X+side*d*6.4,-24,9.72),(X+side*d*6.4,24,9.72),(X,24,12.74),(X,-24,12.74)],terra)
    slab((15*side,-18,8),(9,9,16),stone)
finish('Basilica')
# Temple on a raised podium
def shrine(x,y,sc):
    for k in range(12):slab((x,y+3.1,k*.21),(12.48*sc,12.2-k*.54,.235),stone)
    for j in range(6):
        X=x+(j-2.5)*2*sc
        column(X,y+.67,2.42,7.5,.46*sc)
    slab((x,y+5.33,6.13),(10.61*sc,5.35,7.51),pale)
    slab((x,y+2.6,5.14),(3.31*sc,.16,5.35),dark)
    for j in range(6):
        for k in range(7):
            ell((x+(-1.28+j*.52)*sc,y+2.48,2.93+.68*k),(.071,.061,.071),gold,5,3)
    for z,c,w in [(10.,pale,11.62),(10.4,'88272b',11.52),(10.76,pale,11.98),(10.95,stone,12.28)]:
        slab((x,y+4.05,z),(w*sc,9.37,.292),c)
    face([(x-6.15*sc,y-.69,11.08),(x+6.15*sc,y-.69,11.08),(x,y-.69,13.64)],'d6ac74')
    for d in [-1,1]:
        rod((x+d*6.46*sc,y-.77,11.06),(x,y-.77,13.72),.21,pale)
        face([(x+d*6.43*sc,y-.76,11.13),(x+d*6.43*sc,y+9.32,11.13),(x,y+9.32,13.72),(x,y-.76,13.72)],terra)
        for j in range(5):
            face([(x,y-.82,11.52),(x+d*(3.52-.58*j)*sc,y-.82,11.61+j*.29),(x+d*1.36*sc,y-.82,11.37)],brass)
    ell((x,y-.84,11.94),(.54,.18,.54),gold,10,5)
shrine(-5,20,1.)
shrine(7.5,23,.9)
shrine(0,-29,1.4)
finish('Treasury')
# Speakers' platform and bronze ship beaks. The old Rostra was ornamented with spurs.
for j in range(5):
    slab((4.8,5.46,.17+j*.33),(6.58-j*.42,4.76-j*.46,.34),stone)
for x in [3.2,4.3,5.4,6.5]:
    for k in range(3):rod((x,4.11,.84+k*.24),(x,2.95+k*.08,.92+k*.26),.146,brass,5,.076)
for x in [2.77,6.95]:
    rod((x,6.35,1.52),(x,6.35,2.76),.113,stone)
    ell((x,6.35,2.85),(.173,.18,.18),gold)
for x,y in [(-6.,-6.),(-5.4,6.6),(6.,-7.2)]:
    for j in range(3):slab((x,y,.15+j*.3),(2.34-j*.312,2.34-j*.312,.31),stone)
    column(x,y,.9,4.33,.38)
    ell((x,y,5.62),(.443,.436,.449),brass,12,6)
    for d in [-1,1]:
        for j in range(7):
            face([(x,y,5.62),(x+d*(1.71-j*.128),y,6.37-j*.13),(x+d*.57,y,5.44)],gold)
finish('Rostra')
export('rome')
# Shore works near Dyrrachium and open Thessalian fields
for coast in [True,False]:
    for j in range(-19,54):
        for i in range(-15 if coast else -30,31):
            x=i*1.6;y=j*1.6
            c=('b99d71' if x<4 else '837347') if coast else ('c09c54' if sin(x*.14)+cos(y*.16)>0 else 'ac914c')
            face([(x,y,0),(x+1.6,y,0),(x+1.6,y+1.6,0),(x,y+1.6,0)],tint(c,U(.84,1.12)))
    finish('Plain')
    for s in [-1,1]:
        for j in range(33):
            x=(U(31,65) if coast else U(36,73))*s
            y=U(-30,84)
            z=U(4,17)
            if s==-1 and coast:x-=64
            lathe(x,y,[(-3,19,24),(z*.65,14,16),(z,4,5)],pick(['586039','5d6343','636f53','70704d']),7)
            if not (s==-1 and coast):
                tree(s*U(17,25),y,U(.7,1.49),j%4==0)
    for j in range(19):
        x=U(-53,53);y=U(66,86);z=U(9,24)
        lathe(x,y,[(-3,21,24),(z*.66,12,16),(z,4,5)],pick(['626a56','69634e','5c6952']),8)
    finish('Ridges')
    if coast:
        for x,start,end in [(10,-10,49),(-6,13,35)]:
            for j in range(start*3,end*3):
                h=U(1.63,2.38)
                lathe(x,j/3,[(0,.195,.195),(h,.18,.18),(h+.35,.014,.014)],pick([wood,dark,light]),6)
            for h in [.66,1.3]:rod((x-.19,start,h),(x-.19,end,h),.092,dark)
            for y in range(start,end,7):
                rod((x-.21,y,1.41),(x-1.09,y,0),.128,wood)
        for x in [-12,5]:
            for y in [-7,6,36,43]:tent(x,y,1)
        for j in range(15):
            x=U(-22,-17);y=U(-13,45)
            ell((x,y,.04),(U(.7,2.1),1.2,.65),stone,7,3)
        for j in range(3):flag(-2.2+j*4,40,4.7)
    else:
        for s in [-1,1]:
            for j in range(7):
                x=s*U(11,21);y=U(26,42)
                tent(x,y,s)
                flag(x-s*2.3,y,4.74)
            for j in range(6):flag(s*(6+j*4),-8,4.49)
    finish('Works')
    export('dyrrhachium' if coast else 'pharsalus')
flag(0,0,2.68)
finish('Standard')
export('standard')
# Small Mediterranean cavalry mount, bridled, with saddle cloth and four joint pivots
hide='7c4127'
ell((0,0,1.245),(.376,.886,.411),hide,14,8)
for y in [-.58,.59]:ell((0,y,1.22),(.366,.435,.436),hide,12,6)
rod((0,.46,1.32),(0,1.,1.966),.306,hide,10,.173)
ell((0,1.046,1.966),(.171,.238,.212),hide,12,6)
rod((0,1.117,1.999),(0,1.387,1.667),.168,hide,10,.112)
ell((0,1.395,1.66),(.132,.129,.114),'48302a',10,5)
for s in [-1,1]:
    rod((s*.083,1.032,2.071),(s*.127,1.084,2.301),.062,hide,6,.007)
    ell((s*.159,1.161,1.98),(.028,.041,.039),black,6,4)
    rod((s*.153,1.011,2.11),(s*.123,1.428,1.696),.018,leather,6)
    rod((s*.129,1.384,1.69),(s*.157,1.398,1.72),.04,gold)
    rod((s*.134,1.387,1.697),(s*.267,.29,1.871),.011,dark,5)
    face([(s*.413,-.501,1.462),(s*.403,.35,1.458),(s*.413,.25,.914),(s*.421,-.406,.914)],'253859')
    rod((s*.42,-.408,.919),(s*.421,.25,.919),.023,gold)
    for y in [.57,-.62]:
        ell((s*.224,y,.996),(.159,.196,.366),hide,9,6)
rod((0,-.806,1.42),(0,-1.34,.433),.057,black,7,.139)
for i in range(11):rod((0,.45+i*.042,1.521+i*.046),(0,.328+i*.043,1.774+i*.042),.061,black,6)
ell((0,0,1.553),(.416,.46,.161),leather,10,5)
finish('Mount')
for s in [-1,1]:
    x=s*.224
    for y in [.57,-.62]:
        k='L' if s<0 else 'R'
        k+='Fore' if y>0 else 'Hind'
        rod((x,y,.955),(x,y-.053,.445),.116,hide,7,.066)
        rod((x,y-.053,.445),(x,y,.09),.066,hide,7,.047)
        ell((x,y,.106),(.073,.112,.098),black,7,4)
        finish(k,(x,y,.92))
export('horse')
