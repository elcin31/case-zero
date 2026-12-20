"""Regenerate the original 8-bar theme and field effects (numpy, scipy)."""
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
from scipy.io.wavfile import write
out=Path(__file__).resolve().parents[1]/'art'/'sound'
rng=np.random.default_rng(98)
sr=22050
def emit(name,data):
    write(out/(name+'.wav'),sr,(data/np.max(np.abs(data))*26000).astype('<i2'))
def time(n):
    return np.arange(int(sr*n))/sr
def noise(n,band):
    return sosfilt(butter(2,band,btype='bandpass',fs=sr,output='sos'),rng.normal(size=len(time(n))))
song=time(32)*0
def play(pos,note,length,vol,kind=0):
    t=time(length)
    phase=2*np.pi*440*2**((note-69)/12)*t+.055*np.sin(t*32)
    tone=np.sin(phase)+.28*np.sin(phase*2)+.18*np.sin(phase*3.003)+.075*np.sin(phase*5)
    decay=np.exp(-t*(1.55 if kind==0 else .7))
    envelope=decay*np.minimum(t*(90 if kind==0 else 9),1)*np.minimum(1,(length-t)*5)
    for lag,gain in [(0,1),(.29,.19),(.58,.08)]:
        index=(int((pos+lag)*sr)+np.arange(len(t)))%len(song)
        song[index]+=vol*gain*tone*envelope
for bar,(bass,chord) in enumerate([(38,[53,57,60,64]),(34,[53,57,62,65]),(31,[50,53,58,62]),(33,[49,55,58,64]),(38,[53,57,60,64]),(41,[55,57,60,64]),(40,[55,58,62,65]),(33,[55,58,61,65])]):
    play(bar*4,bass,2.1,1)
    play(bar*4+2,bass+7,1.66,.52)
    for j,key in enumerate(chord):
        play(bar*4+.14+.038*j,key,3.8,.24)
    for beat in [1,2.67,3]:
        t=time(.72)
        a=int(sr*(bar*4+beat))
        song[a:a+len(t)]+=.06*noise(.72,[2800,8000])*np.exp(-7*t)
for start,key,dur in [(2,69,1.6),(3.68,72,.72),(4.5,69,2),(7,65,1.3),(9,62,2.3),(12,61,2.4),(15.65,64,.55),(16.5,65,1.6),(18,69,1.5),(21,67,2.4),(25,65,.88),(26,64,.8),(27,62,1.1),(28,61,2)]:
    play(start,key,dur,.35,1)
emit('nocturne',song)
t=time(5)
emit('rain',noise(5,[220,4700])*.19+noise(5,[60,520])*(.6+.27*np.sin(t*2*np.pi/5)))
emit('mill',np.sin(2*np.pi*66*t)+.64*np.sin(2*np.pi*134*t)+noise(5,[70,620])*.8)
emit('harbor',noise(5,[120,900])*.73+np.exp(-4*(t-2)**2)*(np.sin(t*2*np.pi*110)+.39*np.sin(t*2*np.pi*167)))
t=time(.32)
emit('step',noise(.32,[40,340])*np.exp(-26*t)+noise(.32,[800,1400])*.09*np.exp(-14*t))
emit('shutter',noise(.32,[620,3400])*(np.exp(-64*t)+np.exp(-1700*(t-.11)**2)))
t=time(.7)
emit('door',noise(.7,[50,430])*(.3*np.exp(-33*t)+np.exp(-700*(t-.52)**2))+.033*np.sin(2*np.pi*(260+t*140)*t)*np.sin(4.5*t))
