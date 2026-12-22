from PIL import Image
import numpy as np
from scipy.ndimage import zoom
rng=np.random.default_rng(49)
def layer(n):
    return zoom(rng.normal(size=(n,n)),512/n,order=2,mode='grid-wrap',grid_mode=True)
def pack(arr):return np.clip(arr*39+128,0,255).astype('uint8')
Image.fromarray(np.stack([pack(sum(layer(4*2**i)*.76**i for i in range(7))*.78),
    pack(layer(128)+.4*layer(512)),pack(layer(512))],axis=2)).save('art/grain.png')
