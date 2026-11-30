#!/bin/bash
# Sources: Pixabay sound effects (Pixabay Content License), see docs/ASSETS.md. The original MP3s are not
# committed (the license forbids redistributing them unmodified); download them from Pixabay and set PX_SRC.
# Process the Pixabay sounds into game cues (trim, pitch, reverse, reverb, loudness), mono OGG.
set -e
U=${PX_SRC:?set PX_SRC to the folder with the original Pixabay MP3s}
O=${1:-assets/audio}; mkdir -p $O; T=$(mktemp -d)
CHANT=$U/df581338-yodguard-dark-spell-chant-3-533018.mp3
CAST=$U/50a56963-universfield-spell-casting-229208.mp3
CLOCK=$U/02e865e9-dragon-studio-slow-cinematic-clock-ticking-405471.mp3
HORROR=$U/48aaf5ea-alesiadavina-horror-ambience-sound-4-vol-001-147597.mp3
SCREAM=$U/1c705bbc-phatphrogstudio-monster-demon-voice-death-defeat-scream-582531.mp3
GLASS=$U/2562527c-freesound_community-glass-smash-6266.mp3
GRUNT=$U/fe782b24-phatphrogstudio-intense-swat-soldier-voice-wounded-grunt-583003.mp3
LASER=$U/69d8cb5e-media_man_uk-lazer-gun-432285.mp3
BEAM=$U/f057206e-yodguard-energy-beam-blast-2-482505.mp3
M="aformat=channel_layouts=mono,aresample=44100"
# render: in, filters, target LUFS, out
r(){ ffmpeg -v error -y -i "$1" -af "$M,$2,acompressor=threshold=-26dB:ratio=4:attack=3:release=120:makeup=6,loudnorm=I=$3:TP=-1.5:LRA=7,alimiter=limit=0.8:level=disabled,aresample=44100" -ac 1 -c:a libvorbis -q:a 4 "$O/$4.ogg"; }
r $CAST   "atrim=0.08:1.75,asetpts=N/SR/TB,afade=t=out:st=1.15:d=0.52" -12 px_cast
r $GRUNT  "atrim=0.04:0.56,asetpts=N/SR/TB,afade=t=out:st=0.38:d=0.14" -11 px_hurt
# Gaze beam: the source swells for ~0.5 s before its blast, which made it sound late; start on the
# blast itself and put a sharp crack in front so the sound lands on the frame the beam fires.
ffmpeg -v error -y -i $BEAM -filter_complex "[0:a]$M,atrim=0.5:2.6,asetpts=N/SR/TB,afade=t=in:d=0.004[b];[0:a]$M,atrim=0.5:0.75,asetpts=N/SR/TB,asetrate=44100*0.6,aresample=44100,afade=t=in:d=0.002,afade=t=out:st=0.12:d=0.25,volume=1.4[c];[b][c]amix=inputs=2:duration=first:normalize=0" $T/beam.wav
r $T/beam.wav "afade=t=out:st=1.4:d=0.7" -11 px_beam
# Convergence (your echoes strike as one): the blast pitched lower with a swirl of your cast in
# front and a long hall tail. Bigger and darker than his Gaze; replaces the synthesized chime chords.
ffmpeg -v error -y -i $BEAM -i $CAST -filter_complex "[0:a]$M,atrim=0.5:2.6,asetpts=N/SR/TB,asetrate=44100*0.74,aresample=44100,afade=t=in:d=0.01[b];[1:a]$M,atrim=0.1:1.2,asetpts=N/SR/TB,asetrate=44100*0.85,aresample=44100,lowpass=f=4000,volume=0.7[c];[b][c]amix=inputs=2:duration=longest:normalize=0,aecho=0.8:0.75:140|330|600:0.4|0.3|0.2,apad=pad_dur=0.6" $T/conv.wav
r $T/conv.wav "afade=t=out:st=2.6:d=1.0" -11 px_converge
# 'echoes ready': your cast drawn backwards, a soft dark inhale instead of a bright chime
r $CAST   "atrim=0.08:1.2,asetpts=N/SR/TB,areverse,asetrate=44100*0.85,aresample=44100,lowpass=f=3000,afade=t=in:d=0.3,afade=t=out:st=1.05:d=0.25" -16 px_ready
r $LASER  "atrim=0:0.82,asetpts=N/SR/TB,afade=t=out:st=0.6:d=0.22" -11 px_laser
r $GLASS  "atrim=0.2:1.66,asetpts=N/SR/TB,aecho=0.8:0.6:60|140:0.25|0.15,afade=t=out:st=1.1:d=0.36" -11 px_glass
r $SCREAM "atrim=0:1.95,asetpts=N/SR/TB,aecho=0.8:0.7:90|210:0.3|0.2,afade=t=out:st=1.5:d=0.45" -11 px_scream
# deeper, slower death scream for the true end
r $SCREAM "atrim=0:1.95,asetpts=N/SR/TB,asetrate=44100*0.78,aresample=44100,lowpass=f=5000,aecho=0.8:0.75:120|300|520:0.35|0.25|0.15,apad=pad_dur=0.8,afade=t=out:st=2.4:d=0.85" -10 px_scream_deep
r $CHANT  "atrim=0:3.45,asetpts=N/SR/TB,afade=t=in:d=0.05,afade=t=out:st=2.7:d=0.75" -11 px_chant
# distant whisper-chant for phase III: lower, darker, far away
r $CHANT  "atrim=0:3.45,asetpts=N/SR/TB,asetrate=44100*0.72,aresample=44100,lowpass=f=2200,aecho=0.7:0.8:180|400:0.4|0.3,afade=t=in:d=0.6,afade=t=out:st=3.6:d=1.2" -15 px_whisper
# echo shot: the cast, lower, darker and far away (a ghost of your spell, not a bell)
r $CAST   "atrim=0.08:1.3,asetpts=N/SR/TB,asetrate=44100*0.8,aresample=44100,lowpass=f=2600,aecho=0.7:0.6:110|260:0.35|0.2,afade=t=out:st=0.9:d=0.5" -14 px_echo
# a spell landing on the Watcher: the beam's attack, pitched down into a dark thump
r $BEAM   "atrim=0.05:0.6,asetpts=N/SR/TB,asetrate=48000*0.8,aresample=44100,lowpass=f=4500,highpass=f=120,afade=t=in:d=0.005,afade=t=out:st=0.45:d=0.3" -13 px_hit
# Final Observation riser: the death cry and the chant, deepened and played BACKWARDS, so the reverb
# swells first and the cry snaps off on the blast (2.0 s; audio.ts starts it 2.0 s before the blast)
ffmpeg -v error -y -i $SCREAM -i $CHANT -filter_complex "[0:a]$M,asetrate=44100*0.7,aresample=44100,aecho=0.8:0.85:150|340|620|900:0.45|0.35|0.25|0.18,apad=pad_dur=1.5,areverse[s];[1:a]$M,atrim=0:3.4,asetpts=N/SR/TB,asetrate=44100*0.6,aresample=44100,lowpass=f=1800,aecho=0.7:0.8:200|450:0.4|0.3,areverse,volume=0.5[c];[s][c]amix=inputs=2:duration=first:normalize=0" $T/riser.wav
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $T/riser.wav)
r $T/riser.wav "atrim=start=$(python3 -c "print($D-2.0)"),asetpts=N/SR/TB,afade=t=in:d=1.8:curve=cub,afade=t=out:st=1.94:d=0.06" -11 px_riser
# ...and the slam when the floor fires: the beam's blast an octave down under a deep groan of the
# death cry, with a long tail (no glass: the seals already shatter)
ffmpeg -v error -y -i $BEAM -i $SCREAM -filter_complex "[0:a]$M,atrim=0.5:1.4,asetpts=N/SR/TB,asetrate=44100*0.5,aresample=44100,lowpass=f=2500,afade=t=in:d=0.003[b];[1:a]$M,asetrate=44100*0.55,aresample=44100,lowpass=f=1500,volume=0.45[s];[b][s]amix=inputs=2:duration=longest:normalize=0,aecho=0.8:0.7:180|420|760:0.4|0.3|0.2,apad=pad_dur=0.6" $T/slam.wav
r $T/slam.wav "afade=t=out:st=1.6:d=0.9" -10 px_slam
# frantic ticking; reversed for the rewind charge (time running backwards)
ffmpeg -v error -y -i $CLOCK -af "$M,atrim=0.1:8.1,asetpts=N/SR/TB,asetrate=44100*1.75,aresample=44100" $T/fast.wav
ffmpeg -v error -y -i $T/fast.wav -af "areverse,atrim=0:2.7,asetpts=N/SR/TB,afade=t=in:d=0.4,afade=t=out:st=2.4:d=0.3,acompressor=threshold=-24dB:ratio=6:attack=1:release=60:makeup=8,alimiter=limit=0.8:level=disabled,aresample=44100" -ac 1 -c:a libvorbis -q:a 4 $O/px_clock_rev.ogg
# slow ticking in the false-victory stillness
r $CLOCK  "atrim=0.1:4.6,asetpts=N/SR/TB,aecho=0.8:0.6:250|520:0.3|0.2,acompressor=threshold=-24dB:ratio=4:attack=1:release=80:makeup=4,afade=t=out:st=3.6:d=0.9" -14 px_clock_slow
# horror bed: the sustained middle (4.0-15.5 s) as a seamless 10 s loop (tail crossfaded into head)
ffmpeg -v error -y -i $HORROR -af "$M,atrim=4.0:15.5,asetpts=N/SR/TB" $T/h.wav
python3 - "$T/h.wav" "$T/hl.wav" <<'PY'
import sys, numpy as np, wave
w=wave.open(sys.argv[1]); sr=w.getframerate(); x=np.frombuffer(w.readframes(w.getnframes()),dtype=np.int16).astype(np.float32)
X=int(1.5*sr); body=x[:-X].copy(); tail=x[-X:]
f=np.linspace(0,1,X); body[:X]=body[:X]*np.sqrt(f)+tail*np.sqrt(1-f)
o=wave.open(sys.argv[2],'wb'); o.setnchannels(1); o.setsampwidth(2); o.setframerate(sr); o.writeframes(np.clip(body,-32768,32767).astype(np.int16).tobytes())
PY
ffmpeg -v error -y -i $T/hl.wav -af "acompressor=threshold=-28dB:ratio=3:attack=20:release=300:makeup=6,loudnorm=I=-16:TP=-2:LRA=7,aresample=44100" -ac 1 -c:a libvorbis -q:a 3 $O/px_horror.ogg
rm -rf $T
# Second pass: lift each one-shot to its target loudness with a brick-wall limiter (short transient
# clips stop short of the target under loudnorm's true-peak ceiling).
lift(){ f=$O/$1.ogg; I=$(ffmpeg -hide_banner -i $f -af ebur128 -f null - 2>&1 | grep -E "^\s+I:" | tail -1 | grep -oE "[-0-9.]+"); g=$(python3 -c "print(min(12,$2-($I)))"); ffmpeg -v error -y -i $f -af "volume=${g}dB,alimiter=limit=0.89:attack=1:release=40:level=disabled" -ac 1 -c:a libvorbis -q:a 4 $f.tmp.ogg && mv $f.tmp.ogg $f; }
lift px_cast -12; lift px_hurt -11; lift px_beam -11; lift px_laser -11; lift px_glass -11; lift px_scream -11
lift px_scream_deep -10; lift px_chant -11; lift px_whisper -14; lift px_clock_slow -14; lift px_clock_rev -13; lift px_horror -15
lift px_echo -13; lift px_hit -12; lift px_riser -11; lift px_slam -10; lift px_converge -11; lift px_ready -15
