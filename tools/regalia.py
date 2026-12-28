"""Blender 4.3. Polychrome, single-pose full-length portraits for the council.
All measurements in mm, anterior +Y, floor Z=0. No external geometry or textures.
"""
from pathlib import Path
import sys
import bpy
import bmesh
from math import tau, cos, sin, exp, pi
from mathutils import Vector
sys.path.insert(0,str(Path(__file__).parent))
import effigies as head

OUT = head.OUT / "regalia"
OUT.mkdir(exist_ok=True)
# Height, half shoulder width, tunic, travelling/magistrate's mantle, hair, head angle.
CAST = {
    "caesar": (1780, 201, "922c21", "972131", "695448", -.22),
    "octavian": (1690, 181, "f0e2c6", "993246", "754e36", .16),
    "augustus": (1690, 197, "f9ebce", "e6decb", "967968", -.13),
    "antony": (1830, 222, "711724", "592038", "3a2720", .22),
    "agrippa": (1750, 215, "34495b", "216064", "443427", -.04),
    "pompey": (1740, 219, "d6b471", "73213d", "75634f", .27),
    "cleopatra": (1660, 166, "e6d5aa", "206c71", "302125", -.19),
}
gold, leather, bronze, ivory = 'f7be5b','592e1e','9e6535','f8eaca'
def tint(s, val=1):
    return tuple(min(1., (v*val/255.)**2.2) for v in bytes.fromhex(s))+(1.,)


def mesh(name,vs,fs,colors,ratio=1.):
    data = bpy.data.meshes.new(name)
    data.from_pydata([Vector(p)*.001 for p in vs],[],fs)
    attr = data.color_attributes.new(name="Pigment",type="FLOAT_COLOR",domain="POINT")
    attr.data.foreach_set("color",[v for col in colors for v in col])
    bm=bmesh.new()
    bm.from_mesh(data)
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.000035)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(data)
    bm.free()
    for f in data.polygons: f.use_smooth=True
    obj=bpy.data.objects.new(name,data)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active=obj
    obj.select_set(True)
    if ratio<1.:
        mod=obj.modifiers.new('Portrait', 'DECIMATE')
        mod.ratio=ratio
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return obj


def face(name,collar,crown,eyes,irises,brows):
    # Reuse the measured cross sections of the bust but omit the stone plinth.
    a=CAST[name][-1]
    colors=[]
    points=[]
    for i,((x,y,z),shade) in enumerate(zip(head.verts,head.shades)):
        c = skin
        if i>=crown:
            c=hair
            shade*=1.23
            if queen and 141<=z<=158 and abs(y+10)<104: c=gold
        elif any(b<=i<b+72 for b in brows): c=hair
        elif any(b<=i<b+176 for b in eyes): c='ad957d'
        elif any(b<=i<b+352 for b in irises): c='352722'
        elif 38<z<61 and y>89 and abs(x)<25: c='ae5946'
        elif z<0: shade*=.88
        if name=='caesar' and z>172 and y>33: shade*=.96
        colors.append(tint(c,shade))
        points.append((x*cos(a)-y*sin(a),x*sin(a)+y*cos(a),chin+z))
    mesh('Portrait',points,[f for f in head.faces if f[0]<collar or f[0]>=crown],colors,.206)


def ring(points,colour,old=None,light=1.):
    first=len(V)
    n=len(points)
    for j,p in enumerate(points):
        V.append(p)
        shade=light[j] if isinstance(light,list) else light
        C.append(tint(colour,shade))
        if old is not None:
            k=(j+1)%n
            F.append((old+j,old+k,first+k,first+j))
    return first


def tube(coords,radii,colour,n=8,depth=1.):
    ps=[Vector(p) for p in coords]
    start=None
    for i,p in enumerate(ps):
        direction=(ps[min(i+1,len(ps)-1)]-ps[max(0,i-1)]).normalized()
        if not i:
            axis=Vector((0,1,0)) if abs(direction.y)<.96 else Vector((1,0,0))
        side=direction.cross(axis).normalized()
        axis=side.cross(direction).normalized()
        r=radii[i] if isinstance(radii,list) else radii
        start=ring([p+(axis*depth*cos(j*tau/n)+side*sin(j*tau/n))*r for j in range(n)],colour,start,.83 if i==0 else 1.)
        if i==0: F.append(tuple(range(start+n-1,start-1,-1)))
    F.append(tuple(range(start,start+n)))


def ellipse(x,y,z,w,d,h,c,n=10):
    last=None
    for a in [-1.56,-.96,-.41,.2,.77,1.56]:
        last=ring([(x+w*cos(a)*sin(j*tau/n),y+d*cos(a)*cos(j*tau/n),z+h*sin(a))
                   for j in range(n)],c,last)


def cloth(levels,c,n=36,fold=0):
    last=None
    for z,w,d,x,y,amplitude in levels:
        shade=[]
        pts=[]
        for i in range(n):
            a=i*tau/n
            u=sin(a*fold+.0019*z+sin(a*3)*.65)
            r=amplitude*(u+.27*cos(a*3))
            pts.append((x+(w+r)*sin(a),y+(d+r)*cos(a),z+amplitude*.43*sin(a*5)))
            shade.append(.93+.12*u if amplitude else .97)
        last=ring(pts,c,last,shade)


def arc(start,mid,end,r,c,n=9):
    points=[]
    for i in range(n):
        t=i/(n-1)
        points.append(Vector(start)*(1-t)**2+Vector(mid)*(2*t*(1-t))+Vector(end)*t*t)
    tube(points,r,c,6)


def foot(s):
    x=s*(95 if queen else 121)
    y=67*s
    tube([(x,y,71),(x,y,154),(x-s*12,y*.86,289),(x-s*15,y*.7,351),
          (x-s*18,y*.63,442),(x-s*25,y*.5,501),(x*.73,0,696),(x*.64,0,851)],
          [32,34,55,59,46,54,76,80],skin,12,1.1)
    # A heel, broad toe box and dark stacked sole.
    for z,dy,h,c in [(4,50,21,'342022'),(23,47,37,leather)]:
        cloth([(z,45,128,x,dy+y,0),(z+8,53,134,x,dy+y,0),(z+h,49,126,x,dy+y,0)],
              c,16)
    tube([(x,y+133,44),(x,y+68,57),(x,y+8,87),(x,y,145)],[37,46,48,41],leather,12,1.04)
    if armour:
        tube([(x,y,120),(x,y,174),(x-s*10,y*.9,267),(x-s*12,y*.88,300)],
             [44,43,59,62],leather,12,1.15)
        for z,r,c in [(124,45,bronze),(288,63,bronze),(304,65,gold)]:
            tube([(x-s*z*.032,y*.9,z-7),(x-s*z*.032,y*.9,z+5)],r,c,12,1.15)
        for i in range(3):
            for e in [-1,1]:
                tube([(x-9+e*28,y+41,131+46*i),(x-8,y+50+6*i,154+46*i),
                      (x-7-e*32,y+46+6*i,177+46*i)],4.7,'c48b51',5)
        ellipse(x-10,y+65,296,15,7,17,gold)
    else:
        for i in range(2):
            arc((x-35,y+19,83+i*32),(x,y+79,110-i*28),(x+34,y+19,148-i*30),7,'b67039',6)


def costume():
    bottom=92 if queen else 607 if armour else 237 if key=="augustus" else 435
    hip=940 if not queen else 1056
    r=249 if queen else 233 if armour else 214
    cloth([(bottom,r,178,0,0,14),(bottom+14,r+3,180,0,0,15),(bottom+123,r-13,173,0,0,13),
           (hip-89,181,141,0,0,8),(hip,156,120,0,0,4),(chin-250,W-21,128,0,0,5),
           (chin-111,W-8,112,0,-3,6),(chin-48,62,69,0,-8,3)],robe,56,11)
    cloth([(bottom+13,r+4,182,0,0,15),(bottom+24,r+4,182,0,0,15)],gold,56,11)
    # The mantle hangs from a shoulder brooch, with a woven contrast border.
    prev=None
    for z,w,y,d in [(268,278,-139,79),(289,277,-140,79),(683,258,-166,64),
                    (1090,229,-159,57),(chin-133,W,-127,86),(chin-69,W*.78,-49,55)]:
        angles=[i/40 for i in range(41)]
        points=[(w*cos(t*pi)+23*(1-z/1300),y-d*sin(t*pi)+19*sin(t*34+z*.001),
                 z+sin(t*12)*14+t*43) for t in angles]
        if prev is not None:
            for j in range(40):
                k=len(V)+j
                F.append((prev+j,prev+j+1,k+1,k))
        prev=len(V)
        V.extend(points)
        C.extend(tint(gold if z==289 or j in (0,40) else mantle,.86+.13*cos(t*34+z*.001))
                 for j,t in enumerate(angles))
    if queen:
        # The braided crown covers the whole vault under the royal diadem.
        cloth([(chin+148,80,98,0,-13,2),(chin+167,83,98,0,-14,2),
               (chin+203,70,89,0,-19,3),(chin+225,50,62,0,-20,3),
               (chin+231,2,2,0,-21,0)],hair,48,13)
        cloth([(chin+149,85,103,0,-11,0),(chin+158,85,103,0,-11,0)],gold)
        medallion(0,93,chin+154,11)
    if key=="augustus":
        for sign in (-1,1):
            for i in range(9):
                a=sign*(.44+.254*i)
                x,y=83*sin(a),101*cos(a)-6
                z=chin+156-i*1.7
                tube([(x,y,z),(x+18*cos(a)*sign,y-20*sin(a)*sign,z+14),
                      (x+24*cos(a)*sign,y-27*sin(a)*sign,z+22)],
                     [2,8,1],"cfaa4e",6)
    if armour:
        metal={'caesar':'ac773b','antony':'725136','pompey':'b59055','agrippa':'4b6470'}[key]
        # Anatomical breastplate, modelling the sternum and lower ribs.
        start=None
        for z,w,dep in [(906,174,141),(956,173,139),(1011,171,137),(1080,180,140),
                        (1180,191,148),(chin-230,W,150),(chin-173,W+3,140),
                        (chin-107,W-13,118),(chin-61,72,78)]:
            pts=[]
            for j in range(40):
                a=tau*j/40
                x=w*sin(a)
                y=dep*cos(a)
                if y>0:
                    y+=22*exp(-((abs(x)-94)/67)**2-((z-chin+222)/81)**2)
                pts.append((x,y,z))
            start=ring(pts,metal,start)
        for i in range(22):
            a=tau*i/22
            b=(i+.44)*tau/22
            f=(i-.44)*tau/22
            ramp=sin(a*4+1)*17
            prev=None
            for z,w,dep,c in [(917,182,146,leather),(756+ramp,220,181,leather),
                              (741+ramp,222,183,bronze),(729+ramp,224,184,gold)]:
                prev=ring([(w*sin(ang),dep*cos(ang),z) for ang in [f,a,b,(b+f)*.5]],c,prev)
        for z,r,c in [(924,185,gold),(954,184,leather),(984,182,gold)]:
            cloth([(z-14,r,155,0,0,0),(z+14,r,155,0,0,0)],c)
        for j in range(11):
            a=(j-5)*.24
            ellipse(184*sin(a),155*cos(a),952,12,7,12,gold,7)
        for s in (-1,1):
            arc((s*34,151,chin-224),(s*113,203,chin-285),(s*165,93,chin-217),8,gold)
            arc((s*30,151,chin-210),(s*91,201,chin-192),(s*136,121,chin-232),7,gold)
            tube([(s*143,95,chin-192),(s*146,85,chin-91),(s*131,0,chin-62)],
                 [31,36,32],leather,8,.35)
            ellipse(s*144,104,chin-156,15,10,19,gold)
        medallion(0,164,chin-205,38)
    else:
        # Continuous drape with the sinus hanging over the left side.
        base=mantle if key!='augustus' else 'ece4cd'
        for part in range(2):
            for j in range(36):
                t=j/35
                for i in range(29):
                    u=i/28
                    side=sin(pi*u)
                    if part==0:
                        x=-W-1+u*(2*W-19)+11*sin(t*5)*side
                        z=chin-123-46*u-(123+585*t)*(1-u)-(130+360*t)*side
                        y=99+106*side+5*t
                        a=t*31-3*u+sin(u*4)*t
                    else:
                        x=W-133+t*160+u*(21-5*t)+sin(4*u)*23
                        z=chin-76-u*(chin-334-t*173)
                        y=147+47*side+43*sin(pi*t)
                        a=t*29+sin(u*6)
                    y+=13*cos(a)
                    idx=len(V)
                    V.append((x,y,z))
                    stripe= j in [32,33] if part==0 else j in [28,29,30]
                    dye=gold if queen else ('8e2332' if key=='augustus' else 'edb059')
                    C.append(tint(dye if stripe else base,.87+.13*cos(a-.45)))
                    if j and i: F.append((idx-30,idx-1,idx,idx-29))
    if armour:
        # A gathered paludamentum crossing the opposite shoulder.
        for j in range(19):
            t=j/18
            for i in range(20):
                u=i/19
                drop={'caesar':79,'antony':143,'agrippa':46,'pompey':103}[key]
                x=-W-40+(W+198)*u
                y=74+86*sin(pi*u)+55*u+9*cos(t*17+2*u)
                z=chin-55-39*u-(1-u)*106*t-(drop+66*t)*sin(pi*u)
                idx=len(V)
                V.append((x,y,z))
                C.append(tint(gold if j==17 else mantle,.86+.13*cos(t*17+2*u)))
                if i and j: F.append((idx-21,idx-1,idx,idx-20))
        for k in range(6):
            z=1030+32*k
            r=179+3*k
            arc((-r+24,88,z+20),(0,273,z-100),(r-24,85,z+8),5,bronze)
    else:
        for s in [-1,1]:
            ellipse(s*(W-26),0,chin-131,79,106,82,robe)
    for s in [-1,1]:
        arc((s*164,79,chin-113),(s*88,163,chin-153),(0,128,chin-140),19,mantle)
    medallion(148,130,chin-131,32)


def medallion(x,y,z,r):
    for k,c in enumerate((leather,gold,bronze,gold)):
        v=r*(1-.23*k)
        ellipse(x,y+5*k,z,v,7,v,c,12)


def arm(s):
    start=Vector((s*(W-25),0,chin-151))
    elbow=Vector((s*(W+75),56,chin-448))
    wrist=Vector((s*(W+72),115,chin-696))
    if s==1:
        wrist=Vector((126,283 if not armour else 238,chin-415 if key in ['caesar','pompey','augustus'] else chin-502))
    elif not armour:
        wrist=Vector((-191,202,chin-605))
    delta=(wrist-elbow).normalized()
    tube([start,start.lerp(elbow,.65),elbow,elbow+delta*64,wrist],
         [63,55,47,53,32],skin,12)
    tube([start+Vector((0,0,39)),start.lerp(elbow,.3),start.lerp(elbow,.64)],
         [72,82,84],robe,14)
    tube([start.lerp(elbow,.54),start.lerp(elbow,.608)],86,gold,14)
    if armour:
        for j in range(3):
            tube([start.lerp(elbow,j*.109)+Vector((0,0,51)),start.lerp(elbow,.14+j*.117)],
                 [75,102-j*5],bronze if j==0 else leather,14)
        tube([elbow+delta*119,wrist-delta*14],[54,41],leather,12)
    tube([wrist-delta*39,wrist-delta*23],43,gold if armour or queen else bronze,12)
    palm=wrist+delta*36
    tube([wrist,palm,palm+delta*25],[28,39,34],skin,10,.89)
    side=delta.cross(Vector((0,1,0))).normalized()
    for j in range(4):
        base=palm+side*(j-1.5)*16+Vector((0,18,0))
        tip=base+delta*(53-abs(j-1)*6)
        tube([base,tip+Vector((0,12,0)),tip+delta*9+Vector((0,-7,0))],[10,9,7],skin,7)
    tube([palm-delta*28-side*15,palm+Vector((0,37,0))-side*27,
          palm+delta*19+Vector((0,35,0))-side*14],[15,11,8],skin,7)
    if s==1:
        # Rolled decree, or a command baton carried across the palm.
        item='ba883e' if key in ['agrippa','antony'] else 'efd5a1'
        o=palm+delta*36+Vector((0,-3,0))
        tube([o-side*140,o+side*140],21,item,12)
        for sign in (-1,1):
            tube([o+side*(104*sign),o+side*(119*sign)],23,bronze,12)


for key,(height,W,robe,mantle,hair,angle) in CAST.items():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    queen=key=='cleopatra'
    armour=key not in ('cleopatra','octavian','augustus')
    skin='c98a63' if armour else 'da9b77'
    chin=height-225
    V,C,F=[],[],[]
    head.effigy(key,face)
    for sign in (-1,1):
        foot(sign)
        arm(sign)
    costume()
    mesh('Regalia',V,F,C,.715)
    bpy.ops.object.join()
    obj=bpy.context.object
    obj.name=key
    obj.data.calc_loop_triangles()
    print('REGALIA',key,len(obj.data.vertices),len(obj.data.loop_triangles))
    bpy.ops.export_scene.gltf(filepath=str(OUT/(key+'.glb')),export_materials='NONE',
        export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_animations=False)
