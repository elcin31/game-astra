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
    skin=['c1835d','ad6b49','d29365','bf7b53'][['lucius','tribune','guard','raider'].index(kind)]
    # Tunic, mail cuirass, doubled shoulder pieces and cingulum
    lathe(0,0,[(.64,.265,.196),(.69,.256,.183),(1.05,.17,.12)],red,20)
    lathe(0,0,[(.65,.266,.197),(.669,.264,.196)],brass,20)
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
    rod((0,0,1.4),(0,0,1.58),.092,skin,10)
    if hero or officer:
        for i in range(3):ell((0,-.041,1.44+i*.023),(.25-i*.03,.168-i*.011,.054),red,16,4)
    body=finish('Body',(0,0,1))
    # Head, nose, jaw, cheeks, eyes, brows and bronze Montefortino-style helmet
    lathe(0,0,[(1.495,.056,.068,.05),(1.54,.086,.099,.026),(1.64,.112,.117,.01),(1.741,.103,.106),(1.78,.06,.074)],skin,14)
    lathe(0,.122,[(1.575,.019,.018),(1.59,.021,.032),(1.66,.011,.009)],skin,6)
    for s in [-1,1]:
        ell((s*.046,.117,1.628),(.022,.007,.006),black,6,3)
        rod((s*.022,.128,1.643),(s*.076,.103,1.653),.007,black,5)
        ell((s*.104,0,1.6),(.023,.026,.046),skin,6,4)
    rod((-.027,.123,1.548),(.027,.123,1.548),.004,'73362d',5)
    metal=gold if officer or hero else '998265'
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
for k in ['guard','raider','lucius','tribune']:soldier(k)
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
    ell((x,y,.005),(a,a*U(.45,1.1),a*.19),pick(['916742','a67c59','d5ae80','c29668']),5,2)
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
        ell(p(0,0,5.34),(2*s,1.94*s,1*s),'56602d',9,4)
    else:
        lathe(x,y,[(z+h*s,r*s,r*s) for h,r in [(1,.21),(1.6,.6),(3,.54),(4,.43),(5.4,.2),(6,.01)]],pick(['203326','2e422e','384929']),9)
for i in range(275):
    x=pick([-1,1])*U(13.5,46);y=U(-22,56)
    if abs(y-16)<4.7:continue
    tree(x,y,U(.58,1.69),i%4==0)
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
