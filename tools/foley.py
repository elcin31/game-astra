"""Non-musical contact sounds. Deterministic impacts, leather friction, iron overtones."""
import wave
import numpy as np
from scipy.signal import butter,sosfilt
rate=22050
rng=np.random.default_rng(128)
t=np.arange(int(rate*.87))/rate
def noise(f):
    return sosfilt(butter(3,f,fs=rate,output='sos'),rng.normal(size=len(t)))
def impact(f,decay):
    return np.sin(2*np.pi*t*f)*np.exp(-decay*t)
def save(key,x):
    x[:8]*=np.linspace(0,1,8)
    x[-200:]*=np.linspace(1,0,200)
    with wave.open('art/sound/'+key+'.wav','w') as stream:
        stream.setparams((1,2,rate,0,'NONE','NONE'))
        stream.writeframes((x/np.max(np.abs(x))*27500).astype('<i2').tobytes())
def clink():
    x=np.zeros_like(t)
    for k in range(16):
        contact=impact(rng.uniform(1800,4100),rng.uniform(34,66))+.5*noise(6200)*np.exp(-t*82)
        x+=np.roll(contact,int(rate*rng.uniform(.016,.14)))
    return x
save('parry',impact(2413,7)+.63*impact(4028,18)+.6*impact(1773,15)+noise(6500)*np.exp(-56*t)*3.1)
save('stone',1.8*impact(205,55)+.84*impact(364,58)+.49*noise(5600)*np.exp(-20*t)+clink()*.12)
save('mail',clink())
save('draw',noise(3200)*np.exp(-((t-.186)*7)**2)*.61+np.roll(impact(1974,13)+.6*impact(2347,13),int(rate*.313)))
