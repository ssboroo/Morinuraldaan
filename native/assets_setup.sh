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
