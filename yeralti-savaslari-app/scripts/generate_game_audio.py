from pathlib import Path
import numpy as np
import wave

RATE = 22050
OUT = Path("assets/sounds")
rng = np.random.default_rng(4821)

def save(name, samples, peak=.8):
    samples = samples / max(np.max(np.abs(samples)), .001) * peak
    with wave.open(str(OUT / (name + ".wav")), "wb") as f:
        f.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        f.writeframes((samples * 32767).astype("<i2").tobytes())

def time(seconds):
    return np.arange(round(seconds * RATE)) / RATE

def noise(t, smooth=4):
    return np.convolve(rng.normal(size=len(t)), np.ones(smooth)/smooth, mode="same")

def impact(name, duration, base, texture, variant=0):
    t = time(duration)
    f = base * (1 + variant * .043)
    env = np.minimum(t / .004, 1) * np.exp(-t / (duration / 4))
    body = np.sin(2*np.pi*(f*t + f*.04*(1-np.exp(-t*30)))) + .18*np.sin(2*np.pi*f*2.17*t)
    grain = noise(t, 3 if texture > .6 else 12)
    result = (body*(1-texture) + grain*texture*2)*env
    if "break" in name:
        for offset in [.035,.075,.12]:
            grain_env = np.exp(-np.maximum(t-offset,0)*36)*(t>=offset)
            result += .28*noise(t,5)*grain_env
    save(name, result * np.minimum((duration-t)/.018,1))

def chime(name, notes, duration=.45, decay=.14):
    t=time(duration)
    signal=np.zeros_like(t)
    for index, freq in enumerate(notes):
        d=t-index*.075
        active=(d>=0)
        signal += active*np.minimum(np.maximum(d,0)/.008,1)*np.exp(-np.maximum(d,0)/decay)*(np.sin(2*np.pi*freq*d)+.22*np.sin(2*np.pi*freq*2.01*d))
    save(name,signal*np.minimum((duration-t)/.035,1),.65)

for name,count,seconds,freq,texture in [
    ("soil",4,.16,120,.85), ("rock",4,.19,215,.52),
    ("metal",3,.25,740,.22), ("break",4,.29,95,.82),
    ("crystal",3,.28,1250,.24), ("blocked",2,.13,190,.24),
    ("swing",3,.12,85,.95), ("hit",3,.17,145,.55),
    ("armor",2,.23,440,.46)]:
    for i in range(count):
        impact(f"sfx_{name}_{i+1}",seconds,freq,texture,i)
for name,notes in {
    "gold":[880,1175,1568], "gem":[1175,1568,2093],
    "emerald":[784,1175,1568,1976], "chest":[330,523,784],
    "rare":[523,659,784,1047], "quest":[392,523,659,784],
    "daily":[523,784,1047], "equip":[440,660], "purchase":[587,880],
    "upgrade":[330,440,660,880], "combo3":[659], "combo5":[784,988],
    "combo10":[988,1318,1568], "combo15":[1175,1568,1976],
    "countdown":[660], "go":[784,1175], "match":[440,660,880],
    "boss_clear":[392,523,659,784,1047], "stage":[523,659,784,1047],
}.items(): chime("sfx_"+name, notes, .65 if len(notes)>3 else .36)
for name,d,f,tex in [("pistol",.19,155,.8),("rifle",.15,120,.86),("shotgun",.32,90,.88),("laser",.24,850,.14),("rocket",.48,75,.75),("explosion",.8,48,.83),("hurt",.25,120,.4),("empty",.09,380,.25),("click",.07,560,.3),("deny",.17,130,.16),("boss",.65,58,.28),("defeat",.3,105,.6)]:
    impact("sfx_"+name,d,f,tex)
for i,f in enumerate([56,94,42,112,174,36,62,240,45,32],1):
    t=time(8)
    pad = .35*np.sin(2*np.pi*f*t)*(1+.25*np.sin(2*np.pi*.25*t))
    pad += .15*noise(t,65)
    for start in [1.2,4.9]:
        d=np.maximum(t-start,0)
        pad += .15*(t>=start)*np.exp(-d*4)*np.sin(2*np.pi*(f*5)*d)
    save(f"ambience_{i}",pad*np.sin(np.pi*t/8)**.25,.45)
for name,duration,tempo,root in [("menu",72,2,110),("mine",96,1,82.407),("team",72,2,98),("arena",90,2,73.416),("deathmatch",60,4,73.416),("boss",72,3,65.406)]:
    t=time(duration)
    signal=np.zeros_like(t)
    for bar in range(duration//4):
        sl=slice(bar*4*RATE,(bar+1)*4*RATE)
        u=t[sl]-bar*4
        chord=[1,1.1892,1.4983,1.1225][bar%4]
        attack=np.sin(np.pi*u/4)**.65
        for ratio in [1,1.5,2]:
            f=root*chord*ratio
            signal[sl]+=.13*np.sin(2*np.pi*f*u)*attack
        for beat in range(tempo*4):
            d=np.maximum(u-beat/tempo,0)
            signal[sl]+=.065*(u>=beat/tempo)*np.exp(-d*5)*np.minimum(d*40,1)*np.sin(2*np.pi*root*chord*(2 if beat%3==0 else 3)*d)
    save("music_"+name,signal,.5)
