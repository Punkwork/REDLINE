"""AUDIO-PLAYTEST-001: measure the Reverend Hammer loops (loudness, brightness, density, loop seam).

Usage: python3 tools/analyze_music_loops.py <repo root>  (needs ffmpeg and numpy). Prints JSON per RH id.
Integrated loudness (ebur128) is from the runtime OGG; the other measures come from the WAV master.
"""
import subprocess, re, sys, json, numpy as np, wave, glob, os
root=sys.argv[1]
out={}
for i in range(1,11):
    ogg=f"{root}/godot/audio/music/reverend_hammer/PANOPTICON_loop_{i:02d}.ogg"
    wav=f"{root}/assets/audio/reverend_hammer/masters/PANOPTICON_loop_{i:02d}.wav"
    r=subprocess.run(["ffmpeg","-hide_banner","-nostats","-i",ogg,"-af","ebur128=peak=true","-f","null","-"],capture_output=True,text=True).stderr
    I=float(re.findall(r"I:\s+(-?[\d.]+) LUFS",r)[-1]); LRA=float(re.findall(r"LRA:\s+(-?[\d.]+) LU",r)[-1]); TP=float(re.findall(r"Peak:\s+(-?[\d.]+) dBFS",r)[-1])
    w=wave.open(wav); sr=w.getframerate(); ch=w.getnchannels(); n=w.getnframes(); sw=w.getsampwidth()
    raw=np.frombuffer(w.readframes(n),dtype=np.int16 if sw==2 else np.int32).astype(np.float32)
    x=raw.reshape(-1,ch).mean(axis=1)/ (32768 if sw==2 else 2**31)
    # spectral centroid + low share
    seg=x[:sr*20]; S=np.abs(np.fft.rfft(seg*np.hanning(len(seg)))); f=np.fft.rfftfreq(len(seg),1/sr)
    cent=float((S*f).sum()/S.sum()); low=float(S[f<200].sum()/S.sum()); high=float(S[f>4000].sum()/S.sum())
    # onset density: spectral flux peaks per second
    hop=1024; frames=[np.abs(np.fft.rfft(x[k:k+2048]*np.hanning(2048))) for k in range(0,len(x)-2048,hop)]
    F=np.array(frames); flux=np.maximum(0,np.diff(F,axis=0)).sum(axis=1); thr=flux.mean()+flux.std()
    onsets=int(((flux[1:-1]>thr)&(flux[1:-1]>flux[:-2])&(flux[1:-1]>flux[2:])).sum()); dur=len(x)/sr
    # tempo via autocorrelation of flux
    fl=flux-flux.mean(); ac=np.correlate(fl,fl,'full')[len(fl)-1:]; fps=sr/hop
    lo,hi=int(fps*60/180),int(fps*60/60); lag=lo+int(np.argmax(ac[lo:hi])); bpm=60*fps/lag
    # loop seam: rms of last/first 20ms difference
    seam=float(abs(x[-1]-x[0]))
    # dynamics: rms over 1s windows
    rms=[np.sqrt(np.mean(x[k:k+sr]**2)) for k in range(0,len(x)-sr,sr)]
    out[f"RH-{i:03d}"]={"lufs":I,"lra":LRA,"true_peak":TP,"centroid_hz":round(cent),"low_share":round(low,3),"high_share":round(high,3),"onsets_per_s":round(onsets/dur,2),"bpm_est":round(bpm,1),"dur":round(dur,2),"rms_var":round(float(np.std(rms)/np.mean(rms)),3),"seam_jump":round(seam,4),"sr":sr,"ch":ch}
print(json.dumps(out,indent=0))
