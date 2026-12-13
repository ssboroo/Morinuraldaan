# Recorded audio assets

Place optional, locally downloaded audio files in this folder. The game automatically prefers these recordings and falls back to its procedural placeholder when they are absent.

| Required filename | Intended use | Suggested source |
|---|---|---|
| `horse-gallop.ogg` | Main horse hoofbeats and breathing | [Horse Galloping.wav — Max_Headroom, Freesound](https://freesound.org/people/Max_Headroom/sounds/175356/) |
| `naadam-crowd.ogg` | Continuous outdoor crowd ambience | [Large Crowd at an Outdoor Reception — timothyd4y, Freesound](https://freesound.org/people/timothyd4y/sounds/472606/) |
| `crowd-cheer.ogg` | Finish-line applause / cheering | [Open-air concert applause — LudwigMueller, Freesound](https://freesound.org/people/LudwigMueller/sounds/459162/) |

All three source pages identify the recordings as **CC0**. The horse source is a real horse galloping recording; the crowd sources are real outdoor crowd recordings. Download from the source pages and retain the original license/source information with the project. Freesound may require a free account to download original files.

Convert the downloaded WAV files to OGG Vorbis (FFmpeg):

```bash
ffmpeg -i "Horse Galloping.wav" -c:a libvorbis -q:a 4 horse-gallop.ogg
ffmpeg -i "Large Crowd at an Outdoor Reception.wav" -c:a libvorbis -q:a 4 naadam-crowd.ogg
ffmpeg -i "AMBLM ext day applause.wav" -c:a libvorbis -q:a 4 crowd-cheer.ogg
```

The game loads these filenames automatically when present. The Windows CI currently tests the audio routing and procedural fallback; it does not bundle these recordings automatically because Freesound requires interactive downloads. Until the files are supplied, the procedural hoof/wind fallback remains active. No generated audio is represented as a real field recording.
