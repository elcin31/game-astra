"""Generate short original instrument loops and foley at 22.05 kHz."""
import wave,numpy as np
from scipy.signal import butter,sosfilt
rng=np.random.default_rng(13)
rate=22050
def clock(d):return np.arange(int(d*rate))/rate
def note(t,f):return np.sin(2*np.pi*t*f)
def noise(t,f):return sosfilt(butter(3,f,fs=rate,output='sos'),rng.normal(size=len(t)))
def write(name,a):
    a[:200]*=np.linspace(0,1,200)
    a[-200:]*=np.linspace(1,0,200)
    with wave.open('art/sound/'+name+'.wav','w') as w:
        w.setparams((1,2,rate,0,'NONE','NONE'))
        w.writeframes((a/np.max(np.abs(a))*29000).astype('<i2').tobytes())
t=clock(.6)
for name,f in [('board',170),('step',82),('hit',63)]:
    write(name,(note(t,f-28*t)+3*noise(t,240 if name=='hit' else 500)+.47*noise(t,5000))*np.exp(-t*23))
write('sword',noise(t,1960)*np.exp(-((t-.112)*17)**2))
write('clang',(note(t,1283)+note(t,1712)+.55*note(t,2401))*np.exp(-t*10)+noise(t,6100)*8*np.exp(-t*64))
t=clock(16)
write('wind',noise(t,340)*(.64+.3*note(t,.1875))+.058*noise(t,3100)*(.61+.36*note(t,.5)))
write('river',noise(t,1800)*(.67+.1*note(t,.8125))+.42*noise(t,5000))
for name in ['march','battle']:
    a=.078*note(t,110)+.044*note(t,165.0625)+.028*note(t,220.125)
    for i,k in enumerate([0,7,12,15,14,7,10,7,0,7,12,15,17,15,12,10,5,12,17,19,17,15,14,10,3,7,12,10,7,3,2,7]):
        f=110*2**(k/12)
        u=clock(2)
        b=np.zeros_like(t)
        b[:len(u)]=(note(u,f)+.56*note(u,f*2.002)+.22*note(u,f*3.01)+.14*note(u,4*f))*np.exp(-u*3.1)*(1-np.exp(-u*42))
        a+=np.roll(b,int(rate*i*.5))*(.2 if name=='battle' else .45)
        if i%4==0 or name=='battle':
            a+=np.roll((note(t,56+57*np.exp(-t*14))+.51*noise(t,890))*np.exp(-t*9),int(rate*i*.5))*(1 if i%4==0 else .44)
    write(name,a)
