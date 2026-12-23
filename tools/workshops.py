"""Small scenery clusters, one opaque mesh per reusable set."""
def table(x,y,w=1.48,h=.73):
    for k in range(5):slab((x,y+.146*(k-2),h),(w,.14,.087),pick([wood,light,'825331']))
    for s in [-1,1]:
        for d in [-1,1]:slab((x+s*(w/2-.134),y+d*.276,h*.5),(.088,.09,h),dark)
        slab((x,y+s*.276,h-.096),(w,.076,.124),wood)
def basket(x,y,z):
    lathe(x,y,[(z,.142,.144),(z+.21,.201,.203),(z+.29,.209,.211)],'966338',12)
    for k in range(7):
        r=.16+k*.0087
        lathe(x,y,[(z+.045*k,r,r),(z+.045*k+.018,r+.005,r+.005)],linen,12)
    for k in range(14):
        a=k*tau/14
        rod((x+.145*cos(a),y+.145*sin(a),z),(x+.215*cos(a),y+.215*sin(a),z+.29),.01,'b8905a',4)
    for k in range(9):ell((x+U(-.116,.116),y+U(-.102,.102),z+.31+U(0,.044)),(.064,.061,.059),pick(['a73c26','e2ad51','783b28']),6,3)
basket(0,0,0)
finish('Fruit')
table(0,0,1.12,.409)
finish('Bench')
table(0,0)
basket(-.41,0,.775)
for i in range(4):slab((.29,.061,.8+i*.055),(.57,.45,.049),pick(['983326','57705a','d6a86a','754239']),i*.031)
for s in [-1,1]:
    rod((s*.78,.285,0),(s*.78,.285,2.52),.044,dark)
    rod((s*.78,-.747,0),(s*.78,-.747,2.17),.042,wood)
    rod((s*.78,-.747,2.17),(s*.78,.285,2.52),.046,light)
    rod((s*.78,-.747,2.17),(-s*.78,-.747,2.17),.039,light)
for j in range(10):
    x=-.901+j*.18
    color='8a3527' if j%2==0 else linen
    face([(x,.35,2.59),(x+.18,.35,2.59),(x+.18,-.842,2.17),(x,-.842,2.17)],color)
    face([(x,-.842,2.17),(x+.18,-.842,2.17),(x+.16,-.845,2.02),(x+.08,-.846,1.98),(x,-.841,2.01)],color)
finish('Stall')
for s in [-1,1]:
    slab((s*.69,0,.54),(.091,.11,1.08),dark)
    slab((s*.69,0,.08),(.092,.53,.12),wood)
for h in [.18,.87]:slab((0,0,h),(1.54,.09,.13),light)
for j in range(5):
    x=(j-2)*.25
    rod((x,-.14,.04),(x,.0,1.56),.028,wood)
    rod((x,0,1.54),(x,.046,2.06),.015,iron)
    rod((x,.046,2.06),(x,.06,2.19),.04,silver,4,.002)
finish('Rack')
for sign in [-1,1]:
    X=.66*sign
    for j in range(16):
        def spoke(k):return (X,.546*cos(k*tau/16),.567+.546*sin(k*tau/16))
        rod(spoke(j),spoke(j+1),.061,dark,5)
        if j%2==0: rod((X,0,.57),spoke(j),.029,wood,5)
    for k in range(4):
        slab((.529*sign,0,.71+k*.117),(.054,1.66,.102),pick([light,wood]))
    slab((.36*sign,-1.23,.57),(.082,3.54,.096),wood)
    amphora(.25*sign,.387,.69,pick(['ad653a','d68f57']))
slab((0,0,.62),(1.22,1.68,.125),dark)
rod((-.8,0,.55),(.8,0,.55),.099,wood)
finish('Cart')
for i in range(45):
    a=U(0,tau);r=U(.14,.95);z=U(.18,.54)
    X,Y=r*cos(a),r*sin(a)
    c=pick(['425532','767738','526d40','838348'])
    face([(X*.58,Y*.58,.017),(X+.119,Y-.13,z*.62),(X,Y,z),(X-.133,Y+.104,z*.77)],c)
for i in range(6):
    ell((U(-.72,.72),U(-.61,.61),.065),(.29,.203,.174),pick(['7d7561','5c5246']),6,3)
finish('Brush')
# Quartermaster's open tent. Curtains leave an opening into the lit interior.
for s in [-1,1]:
    for k in range(12):
        y=-1.98+k*.33
        x=2.24*s
        c=pick(['ae794a','c29059','b98251'])
        face([(x,y,0),(x,y+.33,0),(x,y+.33,1.91),(x,y,1.91)],c)
        face([(x,y,1.91),(x,y+.33,1.91),(0,y+.33,3.07),(0,y,3.07)],c)
    for j in [-1.97,1.97]:
        rod((2.21*s,j,0),(2.21*s,j,2.07),.063,wood)
        rod((2.21*s,j,1.93),(0,j,3.08),.068,wood)
    for k in range(9):
        x=s*(.87+.15*k)
        face([(x,-2,0),(x+s*.15,-2,0),(x+s*.15,-2,1.96),(x,-2,1.96)],'932a29' if k!=1 else linen)
    table(s*1.68,.41,.81)
    amphora(s*1.66,.42,.78,'b35e32')
face([(-2.24,2,0),(2.24,2,0),(2.24,2,1.91),(0,2,3.07),(-2.24,2,1.91)],'825436')
slab((0,.24,.013),(2.36,3.29,.019),'6b2b21')
for i in [-1,1]:
    for j in range(4):slab((i*(1.12-.06*j),.24,.027),(.035,3.29,.003),gold if j%2 else 'b87d43')
table(0,1.33,1.78)
for k in range(7):slab((U(-.4,.4),1.27,.777+.008*k),(.61,.39,.007),pick(['d2b579','c09662']),U(-.33,.33))
finish('Praetorium')
for j in range(6):
    slab((j*.126+.064,0,.97),(.123,.08,1.94),pick([light,wood]))
for h in [.21,.91,1.71]:
    slab((.38,-.049,h),(.731,.029,.094),iron)
    for k in range(5):ell((.08+k*.145,-.079,h),(.021,.017,.021),brass,5,3)
finish('Door')
rod((0,0,.01),(0,0,1.61),.051,wood)
lathe(0,0,[(1.36,.073,.073),(1.62,.19,.19),(1.67,.195,.195)],brass,9)
finish('Lamp')
export('dressing')
# Covered courtyard for the portrait camera. Same metre scale as the playable kit.
lathe(0,0,[(-.29,1.72,1.72),(-.21,1.72,1.72),(-.184,1.61,1.61),(-.064,1.61,1.61),(-.055,1.68,1.68),(0,1.68,1.68)],'907456',48)
for j in range(48):
    def band(k,r):return r*cos(k*tau/48),r*sin(k*tau/48),.002
    for a,b,c in [(1.31,1.37,brass),(1.38,1.53,'723129' if j%2==0 else 'd7b785'),(1.55,1.61,brass)]:
        face([band(j,a),band(j,b),band(j+1,b),band(j+1,a)],c)
for i in range(-9,10):
    for j in range(-8,8):
        slab((i,j,-.352),(.991,.991,.1),pick(['766652','7b6451','755f48']))
slab((0,5.08,3.8),(21,.34,9),'483126')
for x in range(-8,9,2):
    slab((x,4.87,2.4),(1.89,.114,5.4),'78332c' if x%4==0 else '524439')
    for s in [-1,1]:
        slab((x+.86*s,4.79,2.4),(.033,.041,5.4),brass)
    column(x,3.27,-.32,5.88,.284)
    for h in [.09,.42,1.09,3.96]:slab((x,4.73,h),(2,.07,.07),brass)
for s in [-1,1]:
    column(1.65*s,.94,-.32,5.16,.27)
    flag(s*1.04,2.04,3.02)
    amphora(s*1.43,1.39,-.32,terra)
    amphora(s*1.21,1.14,-.32,wood)
finish('Atrium')
export('atrium')
