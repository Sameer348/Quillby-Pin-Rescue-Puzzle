"""Synthesises every sound and the music of the game: python3 tool/audio.py. No samples, no borrowed tunes."""
import math, random, subprocess, wave
from array import array

RATE = 22050
rnd = random.Random(7)


def save(name, data, peak=.8):
    top = max(1e-9, max(abs(v) for v in data))
    out = array('h', (int(v / top * peak * 32767) for v in data))
    with wave.open(f'assets/audio/{name}.wav', 'wb') as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE); f.writeframes(out.tobytes())


def note(freq, secs, decay, parts):
    """A struck bar: each part is (ratio, level, how much faster it fades)."""
    n = int(secs * RATE)
    return [min(1, i / 60) * sum(a * math.sin(math.tau * freq * r * i / RATE) * math.exp(-i / RATE * decay * q) for r, a, q in parts) for i in range(n)]


WOOD = [(1, 1, 1), (3.9, .25, 4), (9.2, .08, 9)]
BRASS = [(1, 1, 1), (2.76, .5, 1.6), (5.4, .25, 2.6)]


def noise(secs, decay, smooth):
    v, out = 0, []
    for i in range(int(secs * RATE)):
        v += (rnd.uniform(-1, 1) - v) * smooth
        out.append(v * math.exp(-i / RATE * decay))
    return out


def mix(*layers):
    """Each layer is (start second, level, samples)."""
    out = [0.0] * max(int(s * RATE) + len(d) for s, _, d in layers)
    for s, a, d in layers:
        o = int(s * RATE)
        for i, v in enumerate(d):
            out[o + i] += a * v
    return out


def hz(midi):
    return 440 * 2 ** ((midi - 69) / 12)


save('pull', mix((0, .5, noise(.16, 22, .5)), (.05, 1, note(1240, .5, 9, BRASS)), (.05, .5, note(410, .2, 26, WOOD))), .6)
save('acorn', note(920, .16, 32, WOOD), .5)
save('hiss', noise(.5, 8, .85), .35)
save('grow', mix(*[(i * .05, .8, note(hz(62 + p), .25, 16, WOOD)) for i, p in enumerate([0, 4, 7, 11])]), .5)
save('tap', note(520, .1, 45, WOOD), .4)
save('win', mix(*[(i * .11, 1, note(hz(p), 1.1, 4, BRASS)) for i, p in enumerate([67, 71, 74, 78, 83])]), .65)
save('lose', mix((0, 1, note(hz(57), .6, 6, WOOD)), (.2, 1, note(hz(53), .9, 5, WOOD))), .6)
save('repair', mix(*[(i * .16, 1, mix((0, 1, note(300, .15, 30, WOOD)), (0, .4, noise(.05, 70, .6)))) for i in range(3)], (.55, .8, note(hz(79), 1, 5, BRASS))), .65)

# Music: 16 bars of 3/4 in D lydian. The melody is a seeded walk over each bar's chord, shaped as A A' B A.
BEAT, SCALE = .5, [62, 64, 66, 68, 69, 71, 73, 74, 76, 78, 80, 81]
CHORDS = [(50, (62, 66, 69)), (52, (64, 68, 71)), (47, (62, 66, 71)), (45, (61, 64, 69))]
TURN = [(43, (62, 67, 71)), (50, (62, 66, 69)), (52, (64, 68, 71)), (45, (61, 64, 69))]


def phrase(seed):
    r, at, out = random.Random(seed), 7, []
    for bar in range(4):
        for beat in ([0, 1, 2] if bar % 2 == 0 else [0, 1.5]):
            at = min(len(SCALE) - 1, max(3, at + r.choice([-2, -1, 1, 2])))
            out.append((bar * 3 + beat, SCALE[at]))
    return out


a, b = phrase(21), phrase(34)
length = 48 * BEAT
layers = []
for part, (tune, chords) in enumerate([(a, CHORDS), (a[:-2] + [(9, 69), (10.5, 74)], CHORDS), (b, TURN), (a, CHORDS)]):
    t0 = part * 12
    layers += [((t0 + s) * BEAT, .55, note(hz(p), 1.4, 3.2, WOOD)) for s, p in tune]
    for bar, (bass, chord) in enumerate(chords):
        layers.append(((t0 + bar * 3) * BEAT, .5, note(hz(bass), 1.6, 2.2, [(1, 1, 1), (2, .3, 2)])))
        layers += [((t0 + bar * 3 + 1 + i * .5) * BEAT, .16, note(hz(p), .9, 4, BRASS)) for i, p in enumerate(chord)]
song = mix(*layers)
end = int(length * RATE)
loop = song[:end]
for i, v in enumerate(song[end:]):  # The last notes ring over the start, so the loop has no seam.
    loop[i] += v
save('music', loop, .5)
subprocess.run('afconvert -f m4af -d aac -b 64000 assets/audio/music.wav assets/audio/music.m4a && rm assets/audio/music.wav', shell=True, check=True)
