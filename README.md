# ХҮЛЭГ · The Steppe Run
Монгол ахуйтай, хурдан хэмнэлтэй оригинал arcade морин уралдааны жижиг тоглоом.

## Ажиллуулах
`index.html` файлыг Chrome, Edge эсвэл Firefox-оор шууд нээнэ. Интернет, сервер, нэмэлт сан шаардлагагүй.

- 3 зам: Тал хээр, Алтан говь, Хөвсгөл
- 5 өрсөлдөгч, эрч хүч, шагай, саад, үсрэлт, байр, бариа
- ← → жолоодох, ↑ хурд нэмэх, ↓ сааруулах, Space үсрэх, Shift эрч хүч ашиглах, Esc түр зогсоох
- Гар утасны мэдрэгчтэй удирдлага
- Процедур дүрслэл бүхий хөнгөн перспектив 3D төрлийн Canvas график, локал шилдэг хугацаа

Энэ нь анхны тоглож болох хувилбар. Бүх дүрслэл, зам, код нь оригинал бөгөөд өөр тоглоомын файлыг ашиглаагүй.

## Native 3D Edition (Windows)
Godot 4.4.1 төсөл `native/` хавтаст бий. Бүрэн 3D camera, гэрэл сүүдэр, процедурын анатомитой морь, хөдөлгөөнт үе мөч, унаач, тоос, 3 орчин, 5 өрсөлдөгчтэй. Бүх mesh болон material нь кодоор үүсдэг; гадны asset, сетвер шаардахгүй.

- [Windows build / Actions](https://github.com/ssboroo/Morinuraldaan/actions/workflows/windows.yml): хамгийн сүүлийн амжилттай build-ийн Artifacts хэсгээс Khuleg-Windows-x64 татна.
- Windows x64 portable executable; задлан Khuleg.exe ажиллуулна.
- Godot 4.4.1 редактороор `native/project.godot` нээж хөгжүүлнэ.
- Headless smoke test: `godot --headless --path native -- --smoke-test`.
- Загвар нь процедурын stylized 3D; сканнердсан фотободит морь биш.

## V3 — Wild Steppe / Hard + Online
- Real imported rigged race horse (119k triangles, six animation clips), textured terrain, HDR sky, natural 3D ridges.
- Hard single-player: alternating rock gates, water and log jumps, moving rocks, stamina penalties, faster AI.
- Online host/join: 2–8 players, direct ENet UDP 27844. Host chooses track and starts after another player joins. Same LAN: enter host's local IP; internet: host must expose UDP 27844 through router/firewall or use a private mesh VPN. No public matchmaking or central game relay is included.
- Build from source: `bash native/assets_setup.sh` first, then import Godot. Credits: [native/ASSET_CREDITS.md](native/ASSET_CREDITS.md).

## V4 — Rider & Jump
- Space / J / controller A: buffered jump; available even at zero stamina. Proper obstacle clearance and takeoff pitch. Camera no longer follows jump altitude exactly.
- Four selectable rigged horse models, each with a single-player stat profile. Online retains balanced performance and syncs appearance.
- Rigged human mounted with a custom seated pose, arm/leg/head rotations, saddle-relative movement. Textured pine and fallen-log assets; photogrammetry rock; animated water.
- Jump regression: `godot --headless --path native -- --jump-test` checks a zero-stamina jump actually clears a log and exceeds 1.8m.

## V5 — ХҮЛЭГ / Naadam Edition
- Original Mongolian deel outfit geometry attached to humanoid bones: high collar, asymmetric wrap, sash, geometric gold trim, sleeves, riding boots and rounded Mongolian toortsog. Four rider colors.
- Blue/gold race HUD: position, elapsed time, speed, stamina, pickup count and route progress minimap. 8 single-player racers.
- Festival gateway, waving pennants, red/white course rails, grandstands and ger camps. Five courses: steppe, Gobi, snowy Khuvsgul, Naadam camp, stylized Ulaanbaatar.
- Live 3D title preview; the game remains named ХҮЛЭГ. The reference art is a visual direction, not a pre-rendered representation of actual gameplay.

## V6 — ХҮЛЭГ / Cinematic Edition
New fully textured Mongolian rider from a CC0 source with original mounted rig and two animation tracks, realistic ger and spectator meshes, denser wind-animated meadow patches, 2K scanned gravel/grass textures, photographic mountain sky blending, textile saddle decoration, dynamic reins and cinematic grading. Existing races, controls and online mode remain.

Build requirements: Blender (for deterministic rig/LOD generation) and Godot 4.4.1. Run `bash native/assets_setup.sh` before import. The Windows EXE includes all assets. Default renderer is Compatibility for broad GPU support; on a supported modern GPU, optional command-line `--rendering-method forward_plus` enables SSAO. The actual gameplay remains real-time 3D, not the photoreal concept poster.

## V7 — Custom Hunyuan asset edition
Uses the five user-provided models: horse, rider, saddle, Naadam gate, and ger.
The horse inherits the existing quadruped rig and six animation clips via
weight transfer, while the original rider gets a custom mounted rig.
The AI now independently plans lanes, jumps, consumes stamina, and suffers
collision penalties on the same obstacles as the player.

The personalized graphics are optional local assets (not published as raw
user model files in this public source repository). Extract the separately
provided Khuleg-Custom-Assets.zip into the project root; it contains
native/assets/custom/*.glb. The downloadable V7 Windows EXE embeds them.
Without the asset pack, the source falls back to the previous licensed models.

Build manually via Godot 4.4.1, after asset_setup.sh and extracting the custom
pack. Regression: `godot --headless --path native -- --ai-test` checks that AI
riders actually collide and jump. The custom_pipeline.py/custom_rider.py tools
document the optimization and rigging stages.

## ХҮЛЭГ — Showcase V8

Windows x64 self-contained showcase build: `dist/Khuleg-Showcase-V8.exe`.
- Career: Sum → Aimag → Regional → Ikh Khurd → National Naadam; top-three finish unlocks the next stage, saved locally.
- Quick race and existing direct-IP multiplayer; no Free Ride.
- 15 m/s (54 km/h) capped gallop, gradual acceleration/braking; 9.81 m/s² gravity and 4.8 m/s takeoff, approximately 1.15 m peak.
- New user-provided PBR grandstand, mountain ridge and golden shagai; original horse/character assets unified, gate sizes grow by tournament.
- New dark navy/gold HUD, route and stamina indicators, original Khuleg wordmark.
- Source test commands: `godot --headless --path native -- --jump-test`, `--smoke-test`, `--ai-test`.
- Windows distribution retains the previous 4.4.1 runtime; the pack is rebuilt from verified existing imports and source scripts using `native/build_showcase.py`. The newly supplied GLBs load at runtime. Windows-native execution and public Internet matchmaking require separate verification.

## ХҮЛЭГ — Cinematic Gold Edition V9

- Original cinematic sunset artwork behind a keyboard/mouse-navigable six-action title screen; dedicated career, direct race, host/join, horse selection and settings sections, plus pause/results navigation.
- Minimal transparent gold/ivory race HUD: actual rank, timer, remaining distance, stamina, speed and point-to-point course.
- Three supplied PBR models: fallen_log.glb (jump hazards), broken_fence.glb (alternate jump hazards), and naadam_banner.glb (start/finish). Combine the private V9 asset archive with the standard asset setup. The raw custom model files are not committed.
- Preserves the V8 career, direct-IP multiplayer, 54 km/h maximum speed, gravity and existing AI obstacle mechanics.
- Windows standalone executable: Khuleg-Cinematic-Gold-V9.exe. The included Godot 4.4.1 PE runtime is reused; the package was tested headlessly with Godot 4.7.2. Native Windows execution and actual GPU rendering remain to be verified.
- Regression commands: --ui-test, --jump-test, --ai-test, --smoke-test.

## ХҮЛЭГ — Cinematic Gold V10 / Meter-scale calibration

- A common mesh-bounds-based meter calibration grounds and centers imported static props, with explicit target dimensions rather than arbitrary scale factors.
- Horse body 0.90 uniform model multiplier; adult standing-equivalent rider height 1.62 m; shared saddle/pelvis anchor at about 1.42 m, corrected longitudinal seat placement and real-scale stirrups following both feet.
- Explicit animation advance keeps horse spine, saddle, rider, reins and stirrups synchronized; restrained tail swing reduces merged-rump skin deformation.
- Ger diameter 5.2–6.2 m and height 48% of diameter; pines 4.5–7.5 m; logs and fences 0.65 m high; banner 3.25 m high; gate and grandstand grow gradually by tournament. Mountain meshes remain upright and grounded in distant terrain.
- The V9 supplied GLB assets are unchanged; V9 asset archive is compatible. Cinematic Gold menu and HUD retained.
- New scale regression: `--scale-test` checks calibrated dimensions and pelvis/foot positions of all horses in the first race.
- Windows PE is packaged from the established Godot 4.4.1 template; testing runs headlessly with 4.7.2. Windows native display and GPU performance are not verified here.

## V11 — Proportion-preserving models

- Static imported props now use uniform XYZ scale, normalized from one chosen target dimension. The model's original aspect ratio is never changed by placement. Gate scales by width, other props by height or width appropriate to their intended use. Grandstands are repeated modules rather than stretched crowds; logs and fences are repeated natural-size sections.
- Custom horse restores its original source proportions by applying the inverse of the initial 0.96/1.33/1.50 mesh-fitting factors, keeping its previous world height. Rider pelvis raised from 1.42 m to 1.70 m above ground, saddle scaled uniformly and positioned separately under the pelvis. Rider size 1.692 m standing-equivalent. Existing synchronized spine, reins, stirrups and animations preserved.
- New scale regression explicitly verifies equal X/Y/Z scale on every placed static model, in addition to dimensions and mounted pelvis clearance. Jump, AI, smoke and UI regressions are unchanged.
- Windows executable: Khuleg-Cinematic-Gold-V11.exe. Existing V9 optional model archive remains compatible. Actual mounted asset render checked from front and side; Windows native rendering and FPS are not verified in this environment.


## V12 — Optimized Foundation

- Preserves the V11 horse/rider proportions, saddle clearance, career progress, courses, and multiplayer implementation; V12 work is isolated on the `v12/optimized-foundation` branch.
- Balanced rendering defaults for wider Windows GPU compatibility: 2048 directional shadow map (down from 4096), anisotropic filtering level 2, 60 FPS cap, VSync enabled, and a 60 Hz physics tick.
- In-game Settings now offers persistent Low / Optimized / High presets. Low disables directional shadows and caps at 45 FPS; Optimized uses 2048 shadow resolution and a 60 FPS cap; High uses 4096 shadows and a 120 FPS cap. Camera visibility distance is adjusted per preset. The chosen preset is saved locally in `user://settings.cfg`.
- Keeps the existing Godot Compatibility renderer and 1280×720 baseline. These are conservative defaults, not a claim of a measured FPS gain; actual frame-time profiling on target Windows hardware is still required.
- Windows CI now runs the full existing regression set before export: `--smoke-test`, `--jump-test`, `--ai-test`, `--ui-test`, and `--scale-test`, `--quality-test`.
- Windows x64 artifact: `Khuleg-Windows-x64` from the GitHub Actions run. The artifact is published only if every test and export step succeeds.


## V12.1 — Free Ride Foundation

- Adds a dedicated ЧӨЛӨӨТ УНАЛГА menu entry. It launches the selected existing course without a countdown, AI opponents, obstacle collisions, race finish or career unlock changes.
- Free Ride retains the current horse/rider controls, acceleration, steering, stamina, jumping, camera and graphics presets. The course distance wraps to keep the ride going; Escape returns to the main menu.
- Adds `--free-ride-test` to CI to check the mode remains active, AI riders stay hidden, course obstacles are disabled, and movement continues.
- This is an endless ride over the existing authored race environments, not yet a seamless large-scale open world.


## V12.2 — Race-first polish

- Refined the starting grid into four clear lanes with safer spacing around the player, preserving the existing 8–16 horse tournament field.
- Rebuilt the race countdown as a clear 3 → 2 → 1 → ЯВ! sequence with a brief visual pulse.
- Added a speed-responsive chase camera: wider field of view at gallop speed, subtle turn framing, and a smoother trailing position.
- Improved the horse lean into turns and added a short boost cue while spending stamina.
- Added `--race-flow-test` to validate the starting field and countdown sequence before exporting Windows builds.
- Focus remains on race quality; this does not claim new open-world terrain or measured FPS gains.

## V12.3 — Competitive AI racecraft

- Rival horses now evaluate passing lanes against both obstacle rows and nearby competitors, adding space-aware overtaking rather than selecting lanes from hazards alone.
- AI rivals manage stamina: they conserve energy during normal pace and spend it to chase when behind or sprint in the final section.
- This is a gameplay-system upgrade, not a claim of professional motion capture, photoreal assets, measured performance, or finished AAA production quality.
- The Windows CI regression suite remains the acceptance gate; the new branch commit must pass the AI, race-flow, and export jobs before a Windows build is called verified.

## V12.4 — Naadam atmosphere and finish presentation

- Layered the authored horse/rider animation with speed-synchronized suspension, torso response, rider counter-lean and landing absorption. Existing imported rig animations remain responsible for the primary leg cycle; this is not motion-capture certification.
- Added low-cost instanced roadside spectator silhouettes along the course. Existing Naadam rails, pennants, grandstands, gers and start/finish gates remain in place.
- Added a procedural, dependency-free hoofbeat rhythm and soft wind loop. It follows race state, pauses with the game and stops at the finish.
- Added a low three-quarter finish hero camera, a one-shot Naadam confetti burst and rider victory pose, medal-tier result wording and per-course personal-best time persistence.
- Added `--finish-test` and `--performance-test` to Windows CI. The latter reports a headless 600-tick simulation timing and static-memory delta; it is not a rendered FPS or GPU benchmark.
- Windows CI still must pass before a Windows x64 build is considered verified. Real GPU FPS, memory pressure and frame pacing require testing on target Windows hardware.

## V12.5 — Rig pipeline, animated Naadam crowd and recorded-audio support

- Repaired the Blender asset build: CI now calls the existing `custom_rider.py` instead of the missing `rig_mongol.py`, and the generated crowd asset is named `mongol-crowd.glb` to match the runtime preload.
- The generated Mongolian rider GLB exports a seated skeleton with `Mounted_Idle` and `Mounted_Gallop` animation clips. Rider animation now receives subtle additive torso, head and rein-arm corrections during the race.
- Roadside spectators now use the decimated textured Mongolian character mesh generated by the Blender pipeline when available. MultiMesh instances animate with individual body sway and bob; the low-detail capsule fallback remains only for local fallback/test situations.
- Added `--rig-test` to validate every horse's Skeleton3D and Gallop clip plus the rider's skeleton and mounted animation clips.
- Added `--crowd-test` to require the textured Mongolian crowd asset and verify the animated instancing path.
- Added optional recorded-audio playback for `native/assets/audio/horse-gallop.ogg`, `naadam-crowd.ogg` and `crowd-cheer.ogg`. The CC0 Freesound sources and conversion steps are documented in `native/assets/audio/README.md`.
- Important: the Freesound originals require interactive downloads, so these recordings are not bundled by CI yet. Until they are supplied, the procedural hoof/wind fallback is used. The audio routing test does not claim the real recordings are present.
- Windows CI now includes rig, crowd and audio routing tests before export. Passing CI and a Windows hardware visual/audio test are still required before calling this release verified.

## V12.6 — Cinematic Naadam start and broadcast HUD

- Rebuilt the race HUD as a Mongolian-language broadcast overlay: live position, field size, race clock, horse name/type, course progress, remaining distance, speedometer, stamina and route map.
- Added a centered animated 3–2–1–ЯВ! start card with gold ring and pulse treatment; the countdown remains synchronized to the race simulation.
- Added a cinematic front-facing camera cut during the starting countdown so the player can see the full horse lineup before the camera transitions smoothly back to the chase view.
- Added regression assertions for HUD data, countdown initialization and starting-camera framing in `--race-flow-test`.
- V12.6 is committed on the draft PR branch only; V11 main remains unchanged. Windows CI and visual review are still pending.
