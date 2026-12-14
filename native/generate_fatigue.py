"""Original synthetic loop sources, 22.05 kHz mono PCM. No external samples."""
import numpy as np
from pathlib import Path
out=Path(__file__).resolve().parent/"audio"
out.mkdir(exist_ok=True)
fs=22050
rng=np.random.default_rng(220)
t=np.arange(fs)/fs
def save(name,y):
    (out/(name+".pcm")).write_bytes((np.clip(y,-1,1)*32767).astype("<i2").tobytes())
y=np.zeros(len(t))
for offset,f,gain in [(.05,52,.62),(.25,67,.42)]:
    u=t-offset;valid=u>=0
    y[valid]+=gain*np.sin(2*np.pi*f*u[valid])*np.exp(-u[valid]*24)*np.minimum(1,u[valid]*180)
save("heartbeat",y)
t=np.arange(fs*2)/fs
n=np.convolve(rng.normal(0,1,len(t)),np.ones(12)/12,"same")
env=np.sin(np.pi*t)**2*(.72+.25*np.sin(2*np.pi*t))
save("breathing",n*env*.65)
