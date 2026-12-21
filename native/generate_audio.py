import numpy as np
from pathlib import Path
rng=np.random.default_rng(12); fs=22050
out=Path(__file__).resolve().parent/'audio'
out.mkdir(parents=True,exist_ok=True)
def time(sec):return np.arange(round(fs*sec))/fs
def norm_save(name,y):
 y=np.tanh(y); y=(np.clip(y,-1,1)*32767).astype('<i2');(out/(name+'.pcm')).write_bytes(y.tobytes())
def noise(n):
 x=rng.standard_normal(n);return x
def low(x,k):
 return np.convolve(x,np.ones(k)/k,mode='same')
for name,dec,bass,crunch in [('hoof',23,105,.50),('hoof_snow',25,78,.20),('hoof_wet',19,85,.72)]:
 t=time(.29);n=noise(len(t));y=(.68*np.sin(2*np.pi*bass*t)*np.exp(-26*t)+crunch*low(n,4)*np.exp(-dec*t))*np.minimum(1,t*700)
 norm_save(name,y)
t=time(.40);norm_save('land',(.8*np.sin(2*np.pi*57*t)+.75*low(noise(len(t)),9))*np.exp(-13*t))
t=time(.50);norm_save('impact',(low(noise(len(t)),5)*1.7+.45*np.sin(2*np.pi*(72-35*t)*t))*np.exp(-11*t))
t=time(.35);norm_save('jump',low(noise(len(t)),8)*.8*np.sin(np.pi*t/.35)**2)
t=time(.42);norm_save('pickup',(.38*np.sin(2*np.pi*880*t)+.3*np.sin(2*np.pi*1320*t))*np.exp(-9*t)*np.minimum(1,t*300))
t=time(.22);norm_save('count',.65*np.sin(2*np.pi*440*t)*np.exp(-7*t)*np.minimum(1,t*200))
t=time(.65);norm_save('go',(.55*np.sin(2*np.pi*660*t)+.4*np.sin(2*np.pi*990*t))*np.exp(-5*t))
t=time(4.0);n=low(noise(len(t)),90)*1.5;env=.55+.25*np.sin(2*np.pi*.5*t)+.15*np.sin(2*np.pi*.75*t)
norm_save('wind',n*env)
t=time(4);norm_save('rain',(noise(len(t))*.32+low(noise(len(t)),6)*.45))
# original sparse pentatonic score with bowed/plucked harmonics; loop crossfade via envelope
t=time(12);mel=np.zeros(len(t));notes=[146.83,196.,220.,246.94,293.66,246.94,220.,196.]
for i,f in enumerate(notes):
 t0=i*1.5;mask=(t>=t0)&(t<t0+1.45);u=t[mask]-t0;env=np.minimum(u/.12,1)*np.exp(-1.4*u)*np.minimum((1.5-u)/.15,1)
 mel[mask]+=.35*(np.sin(2*np.pi*f*u+0.7*np.sin(2*np.pi*4.3*u))+.28*np.sin(2*np.pi*2*f*u)+.11*np.sin(2*np.pi*3*f*u))*env
drone=(np.sin(2*np.pi*73.415*t)+.3*np.sin(2*np.pi*110*t))*.09*np.sin(np.pi*t/12)**.4
norm_save('score',mel+drone)

# Original synthesized vowel call and spaced meadow chirps
t=time(3.6)
freq=np.interp(t,[0,.17,.42,1.2,1.45,1.98,2.15,2.9,3.6],[340,454,524,523,587,659,587,523,395])
phase=np.cumsum(2*np.pi*(freq+5*np.sin(34*t))/fs)
vowel=np.sin(phase)+.39*np.sin(2*phase)+.16*np.sin(3*phase)+.08*np.sin(5*phase)
norm_save("giingoo",.62*vowel*np.sin(np.pi*t/3.6)**.72)
t=time(2)
bird=np.zeros_like(t)
for delay,f in [(0,2450),(.22,3230),(.48,2610),(1.15,2350)]:
 u=np.clip(t-delay,0,.17)
 bird+=np.sin(2*np.pi*(u*f+2100*u*u))*np.sin(np.pi*u/.17)**2
norm_save("birds",bird*.45)
