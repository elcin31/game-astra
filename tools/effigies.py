"""Blender 4.3. Static council effigies, millimetre cross sections.
The ancient Tusculum, Meroe and Prima Porta works inform the silhouettes.
All geometry here is original. No scans, photographs, rigs or motion data.
"""
import bpy
import bmesh
from math import cos, sin, sqrt, pi, tau, exp, acos
from mathutils import Vector
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "art"
bpy.ops.wm.read_factory_settings(use_empty=True)
verts, faces, shades = [], [], []


def row(points, last, colour=1.):
    start = len(verts)
    verts.extend(points)
    shades.extend(colour if isinstance(colour, list) else [colour]*len(points))
    n = len(points)
    if last is not None:
        for i in range(n):
            faces.append((last+i, last+(i+1)%n, start+(i+1)%n, start+i))
    return start


def loft(sections, value=1., segments=22):
    prev = None
    for z, x, y, w, d in sections:
        prev = row([(x+w*cos(i*tau/segments), y+d*sin(i*tau/segments), z)
                    for i in range(segments)], prev, value)


def oval(x, y, z, w, d, h, shade):
    loft([(z+h*sin(t), x, y, w*cos(t), d*cos(t))
          for t in ((i/10-.5)*3.138 for i in range(11))], shade, 16)


def sweep(a, b, c, r, value=.96, depth=1., power=.54):
    a,b,c = map(Vector, (a,b,c))
    prev = None
    for j in range(9):
        t = j/8
        pos = a*(1-t)**2+b*2*t*(1-t)+c*t*t
        tangent = ((b-a)*(1-t)+(c-b)*t).normalized()
        axis = tangent.cross(Vector((0,1,0))).normalized()
        other = tangent.cross(axis)
        radius = r*(.025+sin(pi*t)**power)
        prev = row([pos+radius*(axis*cos(u)+depth*other*sin(u))
                    for u in (i*tau/8 for i in range(8))], prev, value)


def bell(x, z, a, b, w, h):
    return exp(-((x-a)/w)**2-((z-b)/h)**2)


def effigy(name, painted_head=None):
    old = name == 'caesar'
    adult = name == 'augustus'
    # Distinct profile, mandible, bridge and attitude of each static portrait.
    pompey, admiral, consul, queen = [name == key for key in
                                        ('pompey','agrippa','antony','cleopatra')]
    length, breadth, nose, jaw = {
        "caesar": (1.055, .95, 119, -.03),
        "octavian": (1., 1., 113, 0.),
        "augustus": (1., 1.025, 113, .01),
        "pompey": (.95, 1.085, 110, .04),
        "agrippa": (.978, 1.05, 115, .085),
        "antony": (1.033, 1.04, 121, .122),
        "cleopatra": (1.02, .947, 117, -.074)
    }[name]
    # Chin to vault: half breadth, rear, front. Flatten the facial mask.
    skull = [(0,3,68,76),(6,25,30,85),(14,39,9,92),(25,49,-18,91),
             (39,59,-40,91),(57,64,-68,88),(80,70,-89,87),(96,73,-98,88),
             (111,74,-101,85),(128,74,-103,89),(143,76,-105,88),
             (164,76,-102,84),(181,72,-94,76),(199,59,-81,59),
             (211,43,-65,39),(219,21,-40,10),(222,.2,-17,-16)]
    prev = None
    for z in range(0,223,3):
        l,h = next((l,h) for l,h in zip(skull,skull[1:]) if l[0]<=z<=h[0])
        w,back,front = [p+(q-p)*(z-l[0])/(h[0]-l[0]) for p,q in zip(l[1:],h[1:])]
        points, shades_row = [], []
        for i in range(64):
            a = (i/64-.25)*tau
            x = w*cos(a)
            f = sin(a)
            y = (front+back)*.5+(front-back)*.5*(f if f<0 else f**.73)
            X = abs(x)
            v = 1.
            if f>0:
                eye = bell(X,z,31,109,20,10)
                cheek = bell(X,z,41,88,21,14)
                brow = bell(X,z,28,125-3*X/55,25,6.5)
                fold = bell(X,z,17+(76-z)*.41,57,2.4,23)
                y += (-9*eye+6.6*cheek+6*brow+3.1*bell(X,z,0,124,9,14)
                      +5*bell(X,z,6,56,22,18)-3*bell(X,z,0,30,18,4)
                      +3*bell(X,z,6,18,16,8)-(3.6 if old else 1.45)*fold
                      -(9 if old else (4 if adult else 2))*bell(X,z,53,60,14,21))
                v -= .24*eye+.14*fold+.10*bell(X,z,5,71,20,4)
                if admiral:
                    y += 6*bell(X,z,21,121+.23*X,27,6)-3.4*eye
                    v -= .11*eye
                elif consul:
                    y += 4*bell(X,z,10,20,20,18)-3*fold+2.7*cheek
                elif pompey:
                    y += 7*bell(X,z,44,66,21,27)-2.4*fold
                    y += 2.8*bell(X,z,5,10,19,12)
                elif queen:
                    y += 2*cheek-1.6*bell(X,z,45,53,18,24)
                if old or pompey:
                    crease = bell(X,z,30,101-.12*X,17,1.8)
                    for k in range(3):
                        crease += bell(X,z,9,142+7*k+cos(X*.11),39,1.18)
                    y -= 1.2*crease
                    v -= .13*crease
            points.append((x*breadth*(1+jaw*exp(-((z-35)/31)**2)),y,z*length))
            shades_row.append(v)
        prev = row(points,prev,shades_row)
    # Inclination of bridge, columella and wings.
    loft([(z*length,0,y,w,d) for z,y,w,d in
          [(70,99,2,2),(75,99,8,11),(81,100,11,nose-100),(87,99,10,nose-101),
           (99,93,9,15),(111,89,8,10),(121,87,9,7),(131,85,11,4),(136,81,1,1)]])
    eyes, irises, brows = [], [], []
    for s in (-1,1):
        oval(s*11,94,79*length,7.6,9,6.2,.92)
        oval(s*10,101,75*length,4,2,1.75,.39)
        def p(x,y,z):
            return (s*x*breadth,y,z*length)
        # Eye under the brow, with a folded upper lid.
        eyes.append(len(verts))
        oval(*p(30,75,109),16,10,7,.98)
        sweep(p(14,86,108),p(29,88,119),p(48,69,109),2.65,.85,1.4)
        sweep(p(14,86,108),p(30,88,100),p(48,69,109),2.15,.94,1.45)
        brows.append(len(verts))
        sweep(p(10,89,120),p(33,91,129),p(56,60,119),3.7,.90,1.22)
        if adult or queen or painted_head:
            irises.append(len(verts))
            oval(*p(29,84.6,109),4.6,1.1,4.6,.41)
            oval(*p(29,85.4,109),2.4,.85,2.4,.19)
        sweep(p(2,98,54),p(6,94,63),p(6,95,71),1.25)
        sweep(p(0,96,53),p(8,101,55 if old else 57),p(26,86,48),3.7,.86,1.25)
        oval(*p(73,0,95),9,15,28,.92)
        oval(*p(78,2,96),5,10,18,.65)
        sweep(p(76,8,71),p(86,24,124),p(70,-7,123),5.4)
        sweep(p(77,0,76),p(84,-12,85),p(79,-9,115),3.7)
    sweep((-24,87,48),(0,106,52),(24,87,48),1.18,.37,1.7)
    sweep((-22,88,47),(0,106,43),(22,88,47),4.3,.91,1.11)
    # Neck, clavicles, drapery and a round fibula with a beaded rim.
    loft([(-108,0,-13,110,85),(-40,0,-10,66,59),(12,0,-12,49,56),
          (57,0,-11,53,59)],.87)
    for s in (-1,1):
        sweep((s*14,44,-61),(s*42,38,-9),(s*57,7,67),7,.89,1.5)
    collar = len(verts)
    loft([(-103,0,0,127,99),(-91,0,0,187,94),(-56,0,0,163,76),
          (-30,0,-8,97,62),(-12,0,-13,57,53)],.79 if adult else .88)
    for k in range(5):
        sweep((-131+6*k,34,-53+k*4),(-4,145,-113+k*14),
              (110-13*k,56,-47+7*k),10,.83+.022*k,1.19)
    for r,y,v in [(26,71,.72),(22,77,.9),(14,80,.72),(9,85,.99)]:
        oval(-109,y,-51,r,6,r,v)
    for i in range(13):
        a = i*tau/13
        oval(-109+18*cos(a),82,-51+18*sin(a),2.2,2.1,2.2,1.)
    # Sweep locks in actual relief. High temples for the Tusculum portrait.
    crown = len(verts)
    hair = .83 if old else (.75 if adult else .79)
    for s in (-1,1):
        for j in range(9):
            y = 52-j*12
            x = 78-.0037*(y+6)**2
            sweep((s*(x-26),y-13,207*length),(s*(x+11),y,175*length),
                  (s*(x-3),y+9,(119-abs(j-3)*6)*length),7 if old else 13,
                  hair+.016*(j%3),1.5)
    # Pompey's raised forelock; Agrippa's low cropped locks; waved temple
    # curls and pronounced bridge for Antonius. A separately lofted royal band.
    if queen:
        oval(0,-95,131,45,39,40,.72)
        for j in range(-6,7):
            x=j*11
            sweep((x,78-.006*x*x,155),(x*1.14,25,268-.009*x*x),
                  (x*.36,-121,153),10,.69+.019*(j%3),1.25)
        loft([(141,0,-10,78,100),(144,0,-10,82,102),
              (154,0,-10,82,102),(158,0,-10,78,100)],1.,48)
        for sign in (-1,1):
            oval(sign*75,12,65,4,4,9,.99)
    for j in ([] if queen else range(-5,6)):
        x=j*11
        y=86-.007*x*x
        z=(205-.004*x*x) if old else (151+.003*x*x+5*sin(j*4)+(0 if adult else 6*cos(j*.7)))
        slide=(-1 if j in [-1,0,3,4,5] else 1)*(10 if adult else 6) if not old else -14
        if pompey:
            slide = -15 if j<0 else 15
            z += 13 + 19*exp(-.38*j*j)
            sweep((x+slide,y,z-15),(x-2*slide,119-.009*x*x,222),
                  (x+slide,38,195),9,.8,1.56)
        if admiral:
            slide = j*.8
            z -= 11
        if consul:
            slide = 11*cos(j*2.7)
            z += 7
            oval(x,y+1,z+9,11,11,10,.81)
        sweep((x*.63,-17,220*length),(x-slide,(62 if old else 86)-.007*x*x,218*length),
              (x+slide,y- (28 if old else 0),z*length),4 if old else 12,
              hair+.02*(j%4),1.32)
        if not old:
            sweep((x*.74,25,206),(x-slide,107-.006*x*x,189),
                  (x+slide,y+1,z-8),6.2,hair+.09,1.3)
    if painted_head:
        painted_head(name, collar, crown, eyes, irises, brows)
        verts.clear()
        faces.clear()
        shades.clear()
        return
    obj=bpy.data.meshes.new(name)
    obj.from_pydata([tuple(a*.001 for a in v) for v in verts],[],faces)
    bm=bmesh.new()
    bm.from_mesh(obj)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(obj)
    bm.free()
    for f in obj.polygons:
        f.use_smooth=True
    # Council portraits occupy a 244x178 viewport once per debate.
    # Preserve the vertex tint and smooth normals when collapsing topology.
    attr=obj.color_attributes.new(name="Stone",type="BYTE_COLOR",domain="POINT")
    base = (.83,.72,.54) if not adult else (.52,.36,.19)
    attr.data.foreach_set("color",[c for v in shades for c in (*[k*v*v for k in base],1.)])
    bust = bpy.data.objects.new(name,obj)
    bpy.context.collection.objects.link(bust)
    bpy.context.view_layer.objects.active = bust
    dec=bust.modifiers.new("Mobile", "DECIMATE")
    dec.ratio = .45
    bpy.ops.object.modifier_apply(modifier=dec.name)
    verts.clear()
    shades.clear()
    faces.clear()
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+'_bust.glb')),export_materials='NONE',
        export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_animations=False)
    bpy.ops.wm.read_factory_settings(use_empty=True)


if __name__ == '__main__':
    for key in ('caesar','octavian','augustus','pompey','agrippa','antony','cleopatra'):
        effigy(key)
