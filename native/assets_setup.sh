#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p assets
get() {
  local name="$1" url="$2" digest="$3"
  if ! printf '%s  %s\n' "$digest" "assets/$name" | sha256sum -c --status 2>/dev/null; then
    curl -fL --retry 3 "$url" -o "assets/$name"
  fi
  printf '%s  %s\n' "$digest" "assets/$name" | sha256sum -c
}
get race-horse.glb https://vinish-models.pages.dev/horses/race-horse.glb 51346672a1207b82909dfe6d1c14fe4ef6d917313c5d450cc9d463bb3fc60310
get grass.jpg https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/sparse_grass/sparse_grass_diff_1k.jpg ae94f2b34597b9108eefd88217f55eccaec6d6b382e858a478ee92df90e66617
get dirt.jpg https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/grass_path_2/grass_path_2_diff_1k.jpg 7f30b163739435c11f500f3818c7bb4922bab5f2734cc9ba6dd36817f0c9a8ab
get dirt-normal.jpg https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/grass_path_2/grass_path_2_nor_gl_1k.jpg 4f6e911619d4c79a6bc340a64eac1e5fcbae8e54ea2674ed1892f6a9a1dfb5fa
get sky.hdr https://dl.polyhaven.org/file/ph-assets/HDRIs/hdr/1k/kloofendal_48d_partly_cloudy_1k.hdr 5477b7dbb2aea4a6947cb36b96339c119f90bf36a03b039af3254b5e6a22896d

mkdir -p assets/rock/textures
get bay-horse.glb https://vinish-models.pages.dev/horses/bay-horse.glb 85615b21bd84c26502be1f3350a0e5026d114851a7b16065bb37be489651b54f
get arabian-horse.glb https://vinish-models.pages.dev/horses/arabian-horse.glb ce6d318656b3fb1a3137c17541935e245dab19fa5969015aa7f3913d084de1eb
get friesian-horse.glb https://vinish-models.pages.dev/horses/friesian-horse.glb 06e59ffa06c1f1d8a7d27428832877a8e7e5f75ff3ec8c4c5def95401dcc08e2
get rider.glb https://models.vinish.dev/people/casual-man.glb 7b1cc870a6ca7a253f28ac847ba79116f781fb5a11d352aa9888b86d81d6b3e8
get pine.glb https://cdn.mint.gg/owned-artifacts/5f06200f17281ac0475fd60fbad5f6baab6b8351a1c314726103f5cf27a1a034 45dfce32a3524108b0af1a5d55c636ffded05a61755a7c5262f4f3c1a6b44ba6
get log.glb https://cdn.mint.gg/owned-artifacts/8e7987717c050b84bf4d4399314607cd23089f978273e777dc8784fcc39205fe ddffe03a4270318a4ea1d0da170a478684bbd85610c7baec4d5b933763700cec
get rock/rock_07.bin https://dl.polyhaven.org/file/ph-assets/Models/gltf/8k/rock_07/rock_07.bin e4a532a6d6cf4a08c288f501b790f32cba0528136a29959ce774c3cd39369e7e
get rock/textures/rock_07_arm_1k.jpg https://dl.polyhaven.org/file/ph-assets/Models/jpg/1k/rock_07/rock_07_arm_1k.jpg 1ed76e9a8542c76bdc6b7b018720ae1f52cd75d9f5ae719f613de3f5032cf4da
get rock/textures/rock_07_diff_1k.jpg https://dl.polyhaven.org/file/ph-assets/Models/jpg/1k/rock_07/rock_07_diff_1k.jpg 8ff1965aa1664cc4abcc0131c44ee2b97ab14d6e131d7a51429ff261eeb101c8
get rock/textures/rock_07_nor_gl_1k.jpg https://dl.polyhaven.org/file/ph-assets/Models/jpg/1k/rock_07/rock_07_nor_gl_1k.jpg 57cb2210951aeb376164fce5f7c65f03e5599def04873b56cad0f173c275d78d
get rock/rock_07_1k.gltf https://dl.polyhaven.org/file/ph-assets/Models/gltf/1k/rock_07/rock_07_1k.gltf efcc2dcaa133ff8ad5c865dc2135772e8f5dbc83fa38db2ee2cf25382436b6e6

# Cinematic edition: licensed source assets
get mongol-man.glb https://cdn.mint.gg/owned-artifacts/268d8b6b41ff96499890450fb5624777b329a7301cccea2d477d66bc9a71ee11 846737de837dd6a7c4c450ed697ae24666fa06b64954a2fedbc4c4b7f2a1e980
get ger.glb https://cdn.mint.gg/owned-artifacts/d05bb28b6d082f1dd8aaf982ff6fa4e3029875b6e74cd60913ba2aca6a0666e5 36e29111cd96c84309ddcc4c9051a4b9abb851bb3ab9d701413c8de6f50fb1be
get alps.hdr https://dl.polyhaven.org/file/ph-assets/HDRIs/hdr/2k/alps_field_2k.hdr 90ef5a4e0c46d0177a06406b59142a6bb426176a85c195fa23d2e443383a9e12
get gravel-road.jpg https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/gravel_road/gravel_road_diff_2k.jpg 6313bb65816f2890a247cb9a5bae003ddef98cf55099d5abaf543a88e0ab3180
get gravel-road-normal.jpg https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/gravel_road/gravel_road_nor_gl_2k.jpg 4fc9dfc7ebfe58e531225dc55b9c89d89c1abb51670e62da086f2a8fa4fb71db
get meadow-grass.jpg https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/leafy_grass/leafy_grass_diff_2k.jpg 8e1c6d21365d4b89bc5a35ab664da98a78dbc3ab9ba6100474881c8619a5b113
get meadow-normal.jpg https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/leafy_grass/leafy_grass_nor_gl_2k.jpg df0cf0ce96e653f033e5b934d5b12995464bda027aa53bd12e329be889aa9f45

if [[ ! -f assets/mongol-rider-rig.glb || ! -f assets/mongol-crowd.glb || rig_mongol.py -nt assets/mongol-rider-rig.glb ]]; then
  blender -b -t 4 --python-exit-code 1 -P rig_mongol.py -- assets/mongol-man.glb assets/mongol-rider-rig.glb
fi

test -s assets/mongol-rider-rig.glb
test -s assets/mongol-crowd.glb
