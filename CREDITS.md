# Credits

## New Sponza

The scene of this demo is **"Sponza 2022"**, the Intel Sample Library's *New Sponza* (the main scene), by Frank Meinl, Katica Putica, Cristiano Siqueira, Timothy Heath,
Justin Prazen, Sebastian Herholz, Bruce Cherniak and Anton Kaplanyan. Additional credit for the reference photos: Katica Putica, Princino.photo, Dubrovnik, Croatia
(<https://www.princinophoto.com>).

- Source: <https://www.intel.com/content/www/us/en/developer/topic-technology/graphics-processing-research/samples.html>
- Licence: **Creative Commons Attribution 4.0 International** (CC BY 4.0), <https://creativecommons.org/licenses/by/4.0/>. The licence text, with Intel's preface (for personal and educational use; this
  demo is free and non-commercial), is the file `credits_license.txt` of the download; it is kept in `game/models/sponza/` after `tools/fetch-assets.sh`, and shipped next to every export.
- Citation:

```bibtex
@misc{sponza22,
  Author = {Frank Meinl and Katica Putica and Cristiano Siqueira and Timothy Heath and Justin Prazen and Sebastian Herholz and Bruce Cherniak and Anton Kaplanyan},
  Year = {2022},
  Note = {https://www.intel.com/content/www/us/en/developer/topic-technology/graphics-processing-research/samples.html},
  Title = {Intel Sample Library}
}
```

**Changes made to the material.** The glTF files are used as Intel published them (`NewSponza_Main_glTF_003.gltf` and its buffer and textures). On import the textures are
reduced to at most 2048 pixels on their longest side and converted to GPU texture formats (Basis Universal UASTC, then BC7 or BC5 in an export), and the geometry is
repacked for the GPU (`.wmdl`); nothing else is modified. The sky picture `kloppenheim_05_4k.hdr` is the one that comes in the same download.

The assets are not part of this repository: `tools/fetch-assets.sh` (or `.ps1`) downloads them from Intel.

## Everything else

The scripts, the scene, the user interface, the materials, the icon and the ball (`tools/make-ball.py`) are the demo's own and are under the [Apache License 2.0](LICENSE), like the Weft
engine in `engine/` (see its `Legal/` folder for the notices of the libraries it uses).
