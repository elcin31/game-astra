"""Portable archive, lid rotates around a real pair of hinge pins. Blender 4.3."""
from pathlib import Path
exec(Path(__file__).with_name('sculpt.py').read_text().split('catalog()')[0])
random.seed(96)
woods = ('632b20','7a3a29','8b4a31','874228','6c3226')
# Mensa, turned feet, stretchers, pegged apron, inset writing board.
for x in (-.68,.68):
    for y in (-.28,.28):
        lathe(x,y,[(0,.069,.069),(.039,.071,.071),(.066,.043,.043),
                   (.11,.036,.036),(.15,.052,.052),(.165,.049,.049),(.20,.033,.033),
                   (.52,.049,.049),(.57,.059,.059),(.61,.049,.049),
                   (.63,.068,.068),(.71,.059,.059)],woods[1],8)
        for h in (.06,.19,.57):
            rod((x,y,h),(x,y,h+.011),.062 if h>.5 else .046,brass,8)
    slab((x,0,.24),(.06,.61,.09),woods[0])
    slab((x,0,.71),(.113,.65,.1),woods[3])
slab((0,0,.24),(1.54,.07,.07),woods[2])
for y in [-.29,.29]:
    slab((0,y,.699),(1.53,.067,.135),woods[0])
    for h in (.645,.749):
        slab((0,y,.0+h),(1.54,.077,.009),brass)
    for i in range(-4,5):
        rod((.17*i,y-.04,.7),(.17*i,y+.04,.7),.018,brass,8)
for i in range(7):
    slab((0,(i-3)*.116,.785),(1.68,.114,.068),woods[(i*3)%5])
slab((0,-.02,.824),(1.24,.634,.012),'552e24')
for y in (-.32,.28):
    slab((0,y,.831),(1.2,.007,.002),brass)
# Circular ink pot, reed pens and sealed rolls.
lathe(.626,.11,[(.819,.065,.065),(.85,.082,.082),(.89,.076,.076),
                 (.924,.045,.045),(.939,.054,.054)],'3d3730',10)
lathe(.626,.11,[(.933,.055,.055),(.95,.055,.055),(.95,.042,.042)],gold,10)
rod((.626,.11,.942),(.626,.11,.946),.043,'13111a',10)
for x,y,h in ((.7,.06,1.18),(.599,.12,1.13),(.668,.188,1.20)):
    rod((.626,.11,.94),(x,y,h),.006,'ddb270',6)
for x,z in [(-.56,.875),(-.676,.875),(-.614,.945)]:
    rod((x,-.227,z),(x,.181,z),.045,'d5ac71',10)
    rod((x,-.232,z),(x,-.227,z),.032,'8c5c37',10)
    for y in [-.14,.083]:
        rod((x,y,z),(x,y+.03,z),.047,'8c1f23',10)
finish('Mensa')
# Hollow document case. Earth tones and bronze match the portable coffer.
cedar='813b22'
slab((0,0,.844),(.69,.43,.028),cedar)
for side in [-1,1]:
    slab((0,side*.206,.955),(.68,.021,.206),cedar)
    slab((side*.337,0,.955),(.023,.433,.206),woods[1])
    for z in (.86,1.052):
        slab((0,side*.219,z),(.698,.01,.018),brass)
        slab((side*.346,0,z),(.012,.43,.018),brass)
    for x in (-.245,.245):
        slab((x,side*.221,.96),(.038,.013,.21),brass)
        for z in (.89,.96,1.03):
            ell((x,side*.231,z),(.007,.005,.007),gold,6,3)
    x=side*.237
    rod((x-.043,.211,1.064),(x+.043,.211,1.064),.023,brass,8)
slab((0,-.225,1.02),(.126,.018,.11),brass)
slab((0,-.239,1.02),(.073,.013,.079),leather)
rod((0,-.24,1.02),(0,-.26,1.02),.02,gold,10)
for x in [-.22,-.11,0,.11,.22]:
    rod((x,-.154,.944),(x,.154,.944),.051,'d5a26c',9)
    rod((x,-.03,.944),(x,.02,.944),.053,'9c2324',9)
finish('Cista')
for i in range(6):
    slab((0,(i-2.5)*.072,1.095),(.701,.071,.06),woods[i%5])
for s in [-1,1]:
    slab((0,s*.217,1.115),(.71,.014,.026),brass)
    slab((s*.245,0,1.128),(.044,.447,.011),brass)
    for k in range(5):
        ell((s*.245,.087*k-.174,1.135),(.011,.011,.006),gold,6,3)
slab((0,0,1.13),(.32,.23,.012),'d9b27b',.06)
for a in [0,pi/2]:
    slab((0,0,1.14),(.424,.009,.006),'a06426',a)
lathe(0,0,[(1.14,.044,.044),(1.154,.05,.05),(1.158,.039,.039)],'981620',13)
finish('Cover',(0,.211,1.064))
# Wax diptych. Fine scored lines, instrument and cords.
for x in [-.129,.129]:
    slab((x,0,1.009),(.25,.297,.018),'ca8a47')
    slab((x,0,1.02),(.224,.275,.007),'642e20')
    for line in range(11):
        y=.116-line*.022
        u=x-.098
        while u<x+.055:
            w=U(.014,.043)
            slab((u+w*.5,y,1.024), (w,.0034,.002),'ce9654',U(-.053,.053))
            u+=w+U(.007,.015)
for y in (-.095,.095):
    rod((0,y,1.0),(0,y,1.03),.008,brass,7)
rod((-.18,-.087,1.028),(.075,-.04,1.028),.005,trim,6,.002)
finish('Deed',(0,0,1.01))
# Medium distance model keeps the ink pot, reed tips and three scrolls in profile.
# Its top plane and feet share the coordinates of the detailed writing desk.
for x in (-.68, .68):
    for y in (-.28, .28):
        lathe(x,y,[(0,.066,.066),(.11,.043,.043),(.56,.048,.048),(.71,.072,.072)],woods[1],5)
    slab((x,0,.24),(.06,.61,.09),woods[0])
slab((0,0,.24),(1.54,.07,.07),woods[2])
for y in (-.29,.29):
    slab((0,y,.699),(1.53,.067,.135),woods[0])
    slab((0,y,.645),(1.54,.077,.009),brass)
slab((0,0,.785),(1.68,.81,.068),woods[3])
slab((0,-.02,.824),(1.24,.634,.012),'552e24')
lathe(.626,.11,[(.819,.065,.065),(.87,.082,.082),(.95,.051,.051)],'3d3730',6)
rod((.626,.11,.94),(.7,.06,1.18),.011,'ddb270',4)
for x,z in [(-.56,.875),(-.676,.875),(-.614,.945)]:
    rod((x,-.227,z),(x,.181,z),.045,'d5ac71',6)
    rod((x,-.14,z),(x,-.11,z),.048,'8c1f23',6)
finish('Outlying')
export('registry')
