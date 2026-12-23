"""Shared rigid fittings. Loaded by sculpt.py after its mesh building helpers."""
import bmesh
def catalog():
    global tag
    # The head socket is 1.49 m above the soles. Soft normals on the skin only.
    for i in range(12):
        tag=.1
        jaw=[.076,.088,.082,.084,.093,.074][i%6]
        w=[.107,.11,.103,.112][i%4]
        nose=.014+(i%3)*.003
        brow=.148+(i%5)*.0016
        chin=-.009 if i>=6 else .001
        lathe(0,0,[(chin,.04,.034,.079),(.015,jaw*.78,.064,.053),(.041,jaw,.085,.032),
            (.069,jaw+.009,.098,.023),(.103,w,.112,.014),(.12,w,.114,.01),(.139,w-.004,.109,.009),
            (.155,w,.119,.007),(.18,w,.118,.004),(.218,.107,.116),(.255,.092,.093),(.289,.054,.072),(.298,.019,.024)],'f9ded0',24)
        for s in [-1,1]:
            ell((s*(w+.002),.002,.11),(.018,.021,.039),'e9bfb1',10,5)
            ell((s*(w+.009),.018,.112),(.011,.005,.024),'bf8575',8,4)
        lathe(0,.122,[(.083,.011,.014),(.092,nose,.031+i%3*.004),(.1,.014,.028),(.159,.011,.005)],'f7d8c3',12)
        for s in [-1,1]:
            ell((s*.014,.131,.091),(.01,.012,.008),'e9bcac',8,4)
            ell((s*.011,.142,.086),(.005,.004,.0028),'8e5142',8,3)
            x=s*(.042+.001*(i%4))
            ell((x,.114,.137),(.025,.007,.010),'b28679',12,4)
            tag=1
            ell((x,.118,.136),(.017,.0048,.0055),'d5b9a2',10,4)
            tag=.3
            ell((x,.122,.136),(.0065,.0031,.0059),'dbd6cd',10,4)
            tag=1
            ell((x,.1245,.136),(.0037,.001,.004),'171313',7,3)
            ell((x-.001,.126,.138),(.0011,.001,.0011),'fff7d9',5,3)
            tag=.1
            for u in [-1,1]:
                rod((x,.124,.141),(x+.018*u,.12,.136),.0014,'ae8470',5,.0011)
                rod((x,.123,.131),(x+.018*u,.12,.136),.0013,'d9ab98',5,.0011)
            tag=.2
            rod((s*.019,.124,brow),(s*.047,.118,brow+.005),.0056,'efdacf',7,.006)
            rod((s*.047,.118,brow+.005),(s*.078,.095,.15),.0056,'efdacf',7,.002)
            tag=.1
            rod((s*.022,.122,.087),(s*.036,.113,.057),.0014,'ce9c8b',5)
        ell((0,.121,.056),(.029,.006,.005),'d49082',12,4)
        ell((0,.12,.063),(.028,.006,.004),'c57f73',12,4)
        rod((-.03,.126,.06),(.03,.126,.06),.0016,'7c4842',5)
        head=finish('Face'+str(i))
        bm=bmesh.new()
        bm.from_mesh(head.data)
        bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=.00001)
        for f in bm.faces: f.smooth=True
        bm.to_mesh(head.data);bm.free()
    tag=.2
    for i in range(1,8):
        ell((0,-.01,.231),(.115,.131,.08+i*.001),'e6d5bd',16,7)
        # Swept tapered locks following the curved crown instead of straight pegs.
        for j in range(28):
            a=j*tau/28
            depth=.226+.016*sin(i*1.6)+.012*sin(a*3+i)
            tip=.144+.057*sin(a)+.008*sin(j*4.2)
            if i==1:tip+=.035
            if i==2:tip-=.012
            if i==6 and sin(a)<-.3:tip-=.055
            last=None
            c=pick(['ebe0d7','deccbd','ffebd4','e7cdb5'])
            for k in range(7):
                t=k/6
                r=.117*sin(t*1.48)+.018*sin(t*2.7)
                phi=a+(.71 if i in (3,5) else -.53)*(1-t)**1.5
                z=tip+(.317-tip)*cos(t*pi/2)
                width=.022*(1.12-.98*t**5)
                mid=V((r*cos(phi),(r+.008)*sin(phi),z))
                u=V((cos(phi),sin(phi),.55*(1.-t)))
                v=V((-sin(phi),cos(phi),0))
                row=[mid+width*(.72*cos(l*tau/6)*u+sin(l*tau/6)*v) for l in range(6)]
                if last:join(row,last,c,jitter=.015)
                last=row
            if i in (3,7):
                ell((.103*cos(a),.111*sin(a),tip+.026),(.024,.024,.027),'eee4d9',7,4)
        for j in range(13):
            x=(j-6)*.014
            ell((x,.035,.288+i*.0017-2.94*x*x),(.023,.054,.023),'e8d8c4',8,4)
        finish('Hair'+str(i))
    for i in range(1,7):
        if i!=1:
            for j in range(-10,11):
                a=j*.15
                if i==2 and abs(j)>3:continue
                h=.051+abs(a)**2*.038
                p=(.087*sin(a),.125*cos(a),h)
                rod(p,(p[0]*.89,p[1]*.83,chin-.012*(i-2)+abs(a)*.045),.019,
                    pick(['d5c1a8','fff0de','e8d2ba']),7,.012)
        if i!=3:
            for s in [-1,1]:
                for k in range(8):
                    t=k/7
                    rod((s*.036*t,.13-.007*t,.079-.009*t*t),(s*(.009+.035*t),.133-.015*t,.067-.015*t*t),.0058,tint('fff1e0',1-.3*t),6,.0023)
        finish('Beard'+str(i))
    tag=.1
    for s in [-1,1]:
        rod((s*.066,.104,.158),(s*.058,.114,.119),.0024,'b97662',5)
        rod((s*.058,.114,.119),(s*.047,.121,.081),.0018,'ffbaa2',5)
        finish('Scar'+str(1 if s==1 else 2))
    for y,h in [(.126,.172),(.124,.18),(.12,.19)]:
        rod((-.039,y-.006,h),(.039,y-.006,h),.0013,'c39281',5)
    for s in [-1,1]:
        rod((s*.047,.113,.124),(s*.071,.099,.12),.0016,'c1907a',5)
    finish('Lines')
    tag=1
    ell((-.049,.115,.086),(.004,.003,.004),'713d31',7,4)
    finish('Mark1')
    rod((.118,.019,.084),(.118,.019,.064),.004,brass)
    ell((.118,.019,.064),(.007,.007,.009),gold,7,4)
    finish('Mark2')
    for i in range(1,4):
        tag=.4
        metal=['','af8852','a5a394','d6a863'][i]
        lathe(0,0,[(.183,.134,.15),(.206,.13,.149),(.267,.115,.13),(.31,.081,.09),(.333,.022,.03)],metal,24)
        for h,c in [(.171,leather),(.18,brass),(.192,trim),(.206,brass)]:
            lathe(0,0,[(h,.139,.161),(h+.009,.138,.158)],c,24)
        lathe(0,-.07,[(.141,.135,.158),(.172,.129,.135)],metal,16)
        for s in [-1,1]:
            rod((s*.113,.046,.179),(s*.094,.071,.036),.033,metal,8,.021)
            for h in [.051,.098,.159]:ell((s*(.109+h*.15),.064,h),(.01,.012,.012),trim,7,4)
        rod((0,0,.32),(0,0,.379),.028,brass)
        if i==3:
            tag=.6
            for j in range(32):
                t=(j/31-.61)*2.1
                r=.33+.012*sin(2*j)
                rod((0,sin(t)*.18,.2+cos(t)*.18),(0,sin(t)*r,.2+cos(t)*r),.019,pick(['93252a','801222','b52623']),5,.031)
        finish('Helm'+str(i))
    tag=1
    for i in range(3):
        length=[.74,.61,.32][i]
        rod((0,0,-.124),(0,0,.146),.024,leather,9)
        for h in [-.069,-.041,-.013,.015,.043,.071]:rod((0,0,h),(0,0,h+.007),.026,brass,8)
        ell((0,0,-.105),(.043,.047,.045),brass,9,4)
        ell((0,0,.097),(.044,.075,.025),gold,10,5)
        tag=.4
        for sign in (-1,1):
            for d in (-1,1):
                face([(sign*.012,0,.116),(0,.036*d,.116),(0,.029*d,length*.79),(sign*.009,0,length*.79)],silver if d==1 else 'e6d9c2')
                face([(sign*.009,0,length*.79),(0,.029*d,length*.79),(0,0,length)],silver)
        tag=1
        finish('Blade'+str(i))
    rod((0,0,-.72),(0,0,1.08),.023,'945634',8)
    rod((0,0,1.08),(0,0,1.37),.053,silver,5,.002)
    finish('Hasta')
    for j in range(14):
        def bow(t):return 0,.22*cos(t),.76*sin(t)
        rod(bow((j-7)*pi/14),bow((j-6)*pi/14),.018,'87431c')
    rod(bow(-pi/2),bow(pi/2),.002,'e2c894',4)
    finish('Bow')
    for i in range(3):
        r=[.32,.292,.355][i];height=[.563,.502,.361][i]
        def sc(u,v,f=0):return (r*u,.15-.115*u*u+f,height*v)
        for k in range(28):
            a=tau*k/28;b=tau*(k+1)/28
            def rim(t,r):return sc(r*cos(t),r*sin(t))
            face([sc(0,0),rim(a,1),rim(b,1)],['821c22','3e5353','324966'][i])
            rod(rim(a,1),rim(b,1),.012,brass,5)
            if k%2==0:ell(rim(a,.93),(.011,.011,.011),gold,5,3)
        tag=.4
        ell(sc(0,0,.014),(.11,.076,.11),brass,12,6)
        rod(sc(0,-.84,.01),sc(0,.84,.01),.019,gold)
        tag=1
        for s in [-1,1]:
            for j in range(5):
                face([sc(0,.06*j,.022),sc(.78*s,.23+j*.096,.027),sc(.3*s,.074*j-.06,.019)],trim)
                face([sc(0,-.05*j,.019),sc(.61*s,-.22-j*.07,.026),sc(.21*s,-.05*j+.05,.017)],gold)
        finish('Shield'+str(i))
    for i in range(3):
        tag=.1
        lathe(0,0,[(.003,.064,.062,.032),(.108,.11,.114),(.213,.106,.114),(.285,.063,.071)],'ffe5d2',9)
        # Medium LOD still needs the main planes of the face in a group shot.
        lathe(0,.109,[(.087,.018,.025),(.111,.016,.029),(.154,.007,.008)],'eed1bf',5)
        for side in (-1,1):
            rod((side*.024,.116,.14),(side*.067,.097,.142),.008,'67433a',4)
        rod((-.026,.11,.06),(.026,.11,.06),.005,'8e5247',4)
        tag=.4 if i else .2
        lathe(0,-.014,[(.151,.13,.143),(.23,.132,.156),(.306,.078,.091),(.336,.019,.02)],['dda974','ae8c5a','adac96'][i],9)
        if i:
            for d in [-1,1]:rod((d*.106,.054,.184),(d*.083,.079,.03),.033,'b28d5d',5)
        finish('FarHead'+str(i))
    tag=1
    export('fittings')
