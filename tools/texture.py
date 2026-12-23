from PIL import Image
import numpy as np
from scipy.ndimage import zoom
rng=np.random.default_rng(49)
def layer(n):
    return zoom(rng.normal(size=(n,n)),512/n,order=2,mode='grid-wrap',grid_mode=True)
def pack(arr):return np.clip(arr*39+128,0,255).astype('uint8')
Image.fromarray(np.stack([pack(sum(layer(4*2**i)*.76**i for i in range(7))*.78),
    pack(layer(128)+.4*layer(512)),pack(layer(512))],axis=2)).save('art/grain.png')

# Tangent-space mail links. Pack AO in blue, the two signed gradients in RG.
y,x=np.indices((512,512))/64.
def ring(a,b):
    d=np.hypot((a%1-.5)*.84,(b%1-.5)*1.48)
    return np.exp(-((d-.335)/.074)**2)
h=np.maximum(ring(x,y),ring(x+.5,y+.5)*.85)
dx=(np.roll(h,1,1)-np.roll(h,-1,1))*2
dy=(np.roll(h,1,0)-np.roll(h,-1,0))*2
norm=np.sqrt(dx**2+dy**2+1)
Image.fromarray(np.stack([127+dx/norm*127,127+dy/norm*127,82+h*171],axis=2).astype('uint8')).save('art/links.png')
