"""Portable document coffer, in metres. Original geometry, no texture atlas."""
from pathlib import Path
exec(Path(__file__).with_name('sculpt.py').read_text().split('catalog()')[0])
random.seed(95)
cedar = ['742d1d','63281d','813b22','78321a']
slab((0,0,.148),(.696,.433,.289),leather)
for i in range(5):
    slab((0,0,.044+.055*i),(.71,.445,.054),cedar[i%4])
for i in range(7):
    slab((0,.062*i-.186,.317),(.698,.061,.061),cedar[i%4])
for z in [.023,.27,.325]:
    for s in [-1,1]:
        slab((0,s*.227,z),(.727,.014,.025),brass)
        slab((s*.36,0,z),(.012,.455,.025),brass)
for s in [-1,1]:
    # Cast pull at the distance of the courier's gloved hands.
    rod((s*.434,-.086,.19),(s*.434,.086,.19),.022,brass,9)
    for u in [-1,1]:
        rod((s*.355,u*.086,.19),(s*.434,u*.086,.19),.018,brass,9)
        rod((s*.365,u*.086,.19),(s*.38,u*.086,.19),.04,gold,9)
        x=s*.252
        slab((x,u*.227,.18),(.059,.013,.342),leather)
        slab((x,u*.235,.18),(.043,.008,.342),brass)
        for z in [.03,.11,.21,.321]:
            ell((x,u*.241,z),(.01,.008,.01),gold,7,3)
        slab((s*.34,u*.21,.169),(.046,.044,.336),brass)
    slab((s*.252,0,.351),(.048,.46,.014),brass)
    for k in range(5):
        ell((s*.252,k*.102-.204,.359),(.011,.011,.007),gold,7,3)
    slab((0,s*.229,.264),(.132,.014,.126),brass)
    slab((0,s*.24,.263),(.087,.012,.075),leather)
    rod((0,s*.229,.268),(0,s*.255,.268),.026,gold,10)
    slab((0,s*.256,.263),(.008,.003,.022),black)
# Bound packet under crossed flax cords, sealed with a wax disk.
slab((0,0,.36),(.365,.26,.024),'e4bf87',.07)
for k in range(2):
    d=.002 if k else -.002
    rod((-.317,d,.362),(-.176,d,.382),.006,'d2a15c')
    rod((-.176,d,.382),(.174,d,.382),.006,'f0cd88')
    rod((.174,d,.382),(.32,d,.356),.006,'d2a15c')
    rod((d,-.222,.365),(d,.222,.365),.006,'d2a15c')
    rod((d,-.132,.382),(d,.132,.382),.006,'f0cd88')
lathe(0,0,[(.379,.049,.048),(.391,.053,.054),(.399,.048,.045)],'9a1725',15)
lathe(0,0,[(.399,.041,.039),(.402,.037,.036)],'71131d',15)
for i in range(8):
    a=tau*i/8
    rod((0,0,.405),(.03*cos(a),.03*sin(a),.405),.0032,'d46643',5)
finish('Testament')
export('coffer')
