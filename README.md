# ХҮЛЭГ · Windows x64

**[Windows хувилбар татах](https://github.com/ssboroo/Morinuraldaan/releases/latest/download/Khuleg-Windows-x64.zip)** · [Хувилбарууд ба SHA-256](https://github.com/ssboroo/Morinuraldaan/releases) · [Алдаа мэдээлэх](https://github.com/ssboroo/Morinuraldaan/issues)

ZIP файлыг бүрэн задлаад `Khuleg.exe`-г нээнэ. Суулгах шаардлагагүй. EXE нь дижитал гарын үсэггүй. PowerShell дээр `Get-FileHash .\Khuleg-Windows-x64.zip` ажиллуулж, гарсан утгыг тухайн хувилбарын `SHA256SUMS.txt` файлтай тулгаж болно.

![Хүлэг тоглоомын нүүр ба үндсэн цэс](docs/title.jpg)

## Windows 1.0.129 · Шинэ цэс ба уралдааны дэлгэц

Нүүр зураг нь тоглоомд зориулан бүтээсэн зураглал. Дараах кадруудыг Godot хөдөлгүүрийн нийцтэй горимд авсан. Гарааны зурагт үндсэн камер болон өрсөлдөгчид харагдана. Саад тус бүрийг харуулахын тулд туршилтын үед бусад морьдыг нууж, тоглогчийг тухайн хэсэгт байрлуулсан.

| Горим сонгох | Сумын наадмын гараа |
| --- | --- |
| ![Горимууд](docs/menu.jpg) | ![Гараа](docs/gameplay.jpg) |

Байр, хугацаа зүүн дээд буланд, үлдсэн зай голд, хурд ба тамир баруун доод буланд харагдана. Аяллын үед **Tab** дарж удирдлагын зааврыг дэлгэнэ.

### Саадыг хэрхэн давах вэ?

- **Мод, сүрлэн саад ба голын гарам** ойртоход дэлгэцийн доод хэсэгт зай, үсрэх дохио гарна. “ОДОО ҮСЭР” гэж харагдахад Space, J эсвэл удирдлагын A товчийг дарна.
- **Хадан гарц, сүрлэн хаалга** таарвал хөх ногоон тэмдгүүдийн дундуур гарна. Заасан зүгт жолоодоод “ЗӨВ ЧИГЛЭЛ” гармагц чигээ барина.
- **Өнхөрч буй боодол** хаана ирэхийг тоглоом таны хурдаар тооцоолж, тойрох чиглэлийг заана.

| Үсрэх саад | Тойрох гарц |
| --- | --- |
| ![Модон саад](docs/log.jpg) | ![Тойрох чиглэл](docs/rock.jpg) |
| ![Сүрлэн саад](docs/brush.jpg) | ![Сүрлэн хаалга](docs/slalom.jpg) |
| ![Голын гарам](docs/water.jpg) | ![Өнхөрч буй боодол](docs/moving.jpg) |

![Аяллын дэлгэц](docs/explore.jpg)

## Наадам

- **Тохиргоо → Наадам** хэсэгт тухайн замын үндсэн тоо, 50 эсвэл 100 морь сонгоно. Том уралдаан ганцаарчилсан горимд ажиллана. Tab дарж барихад FPS харагдана.
- Уралдааны замын өндрийг Хүй долоон худаг, Говь, Алтай, Хэнтий, Орхоны өгөгдлөөс тоглоомд тохируулан гаргасан. Өгсүүрт хурдаа тооцож, бороотой үед шавартай мөрөөс гарч давхиарай.
- Адууны аж ахуйд бойжуулсан үр төлөө сонгож, үнийг үзээд худалдах эсэхээ баталгаажуулна. Унаж байгаа болон өөрийн үр төлтэй адууг худалдах боломжгүй.
- Нэг дотоод сүлжээнд найзуудтайгаа уралдахад нэг тоглогч HOST дарж IP хаягаа хуулан бусдад өгнө. Бусад нь хаягийг оруулж JOIN дарна. Найм хүртэл тоглогч, UDP 27844. Олон сүлжээний адаптертай бол зөв хаяг сонгогдсон эсэхийг шалгаарай.

## Өмнөх загварын шинэчлэл

![Дөрвөн үндсэн загвар](docs/variants.jpg)

### Өмнөх ба шинэ хувилбарын харьцуулалт

| Windows 1.0.121 | Windows 1.0.126 |
| --- | --- |
| ![Өмнөх унаач](docs/old-rider.jpg) | ![Унаач, эмээл, хазаар](docs/rider.jpg) |
| ![Өмнөх уралдааны зам](docs/old-road.jpg) | ![Хашлага, модон саад, замын мөр](docs/road.jpg) |
| ![Өмнөх уяачийн хот](docs/old-camp.jpg) | ![Гэр, бэлчээр](docs/camp.jpg) |

Зургуудыг Godot-ийн нийцтэй горимд авсан. Харьцуулалтын кадруудад мэдээллийг нууж, хоёр хувилбарыг ижил өнцгөөс харуулав. Дөрвөн загварыг харьцуулахын тулд морьдыг зэрэгцүүлэн байрлуулсан.

## Уралдаан

| Үйлдэл | Гар | Тоглоомын удирдлага |
| --- | --- | --- |
| Жолоодох | A / D эсвэл ← / → | Зүүн хөшүүрэг |
| Хурд нэмэх | W эсвэл ↑ | RT |
| Сааруулах | S эсвэл ↓ | LT |
| Эрч нэмэх | Shift | RB |
| Үсрэх | Space эсвэл J | A |
| Түр зогсоох | Esc | Start |
| Камер солих | V | |
| Бүтэн дэлгэц | F11 | |

Ганцаарчилсан уралдаанд замын 25%, 50%, 75% дээр хувийн рекордын дундаж хэмнэлээс хэдэн секундээр түрүүлж эсвэл хоцорч байгааг харуулна. Цонх солиход уралдаан түр зогсоно. Тал нутгаар аялахдаа F6-аар бүс, F7-гоор улирал, B-ээр цаг агаар, N-ээр өдөр шөнийг солино.

## Windows багц

[GitHub Actions](.github/workflows/windows.yml) нь Godot 4.4.1 ашиглан загвар, дуу, газрын өндрийн өгөгдлийг бэлтгэж, Windows x64 EXE үүсгэнэ. Windows runner дээр ZIP-ийн SHA-256 дүнг тулгаад тоглоомыг дэлгэцгүй горимд ажиллуулж шалгана. Энэ багц газрын гадаргууг хөдөлгүүрийн өөрийн торон загвараар дүрсэлнэ. Terrain3D DLL шаардахгүй.

[Ашигласан бүтээлийн эх сурвалж](native/ASSET_CREDITS.md) · [Удирдлагын заавар](native/WINDOWS.txt)

## Хөгжүүлэлтийн түүх

Доорх тэмдэглэл нь өмнөх туршилтын хувилбаруудыг тайлбарлана. Зарим нэмэлт загвар, тусдаа багцын заавар одоогийн Windows хувилбарт хамаарахгүй.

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

## V12 — AAA-direction playable draft

This is a vertical-slice draft, not a claim of a finished AAA production.
- Five track-specific lighting/weather profiles: clear steppe, warm Gobi, snowy mountain, rain, golden-hour festival. Snow/rain particles, wet surface shading, fog and original sky tints.
- Original procedural PCM sound design (hoof surfaces, jump, landing, hit, reward, countdown, ambient wind/rain and instrumental menu music). Generate reproducibly with `python native/generate_audio.py` (NumPy); packaging also generates audio if absent.
- Jump-specific bind-pose-derived leg articulation layered over gallop, existing synchronized rider/saddle/reins retained. Improved steering inertia, uphill/downhill speed influence, camera impact feedback and three chase cameras (V).
- Different obstacle row sequences per replay; deterministic online race seed. Existing max speed and jump gravity unchanged.
- Career profile persists races, wins, medals, token rewards, and best times per stage. Result screen includes peak speed, clears and hits. Prior unlock save preserved.
- Low/balanced/high visual presets, master volume control, visible starting and finish markings.
- Standalone Windows x64: Khuleg-AAA-Draft-V12.exe. Uses the existing 4.4.1 embedded runtime. The package was tested headlessly with Godot 4.7.2; native Windows rendering, actual GPU performance and Internet multiplayer still require testing. No Steam matchmaking, full motion-capture IK, or production AAA asset quality is represented as complete.
- Regression: --v12-test, --scale-test, --jump-test, --smoke-test, --ai-test, --ui-test.

## V13 — Stable Edition

- Dedicated МИНИЙ ХҮЛЭГ (My Horse) menu with live 3D preview, rotation, per-horse naming, five selectable coat variants, XP and individual race/win counts.
- Four trainable stats (speed, endurance, jump, handling), five levels each. Training requires tokens and progressively more XP. Race rewards feed the same persistent wallet; a single 80-token starter grant is added when migrating from V12.
- Three equipment slots (saddle, bridle, stirrups), three tiers each; items purchased per horse, separately equipped/unequipped without charging twice. Equipment affects offline racing and visually changes saddle color/studs, reins and stirrup metal. Upgrade effects are excluded online.
- Five coat appearances currently share the existing custom rigged horse geometry; the five separately generated horse reference images are not separate GLB meshes until those models are supplied and rigged.
- V12 save file retains prior records and adds stable sections. Tests: --stable-test covers purchase/ownership, XP, wallet, per-horse independence, save/readback and menu navigation. Existing regression tests retained.
- Windows x64 standalone: Khuleg-Stable-Edition-V13.exe; native Windows visual/GPU verification remains outstanding.

## V14 — Emerald Gold Edition

- Four distinct newly supplied horse geometries (chestnut, dun, palomino, black) join the original bay. Original rig's six animation clips and skin hierarchy transferred via nearest-neighbor weights, with per-model inverse bind-space proportion correction and saddle seat height. New source coats retained. No duplicated archive imported twice.
- Fifth unique upload is a detailed river ford mesh; animated translucent water, terrain depression, road openings and splash particles integrated. Procedural blue/gold energy medallion replaces the previous rectangular pickup.
- Reference-inspired HUD uses centered semicircle speed gauge and green stamina, rank, time, course progress, actual route map, pickup counters and dynamic obstacle warning. Six-second starting sequence includes idle horse animations and camera transition to chase view. Main menu uses live 3D horse and scenery with emerald/gold overlay, not a baked screenshot.
- V13 stable, gear, training, profile, V12 weather/audio and direct-IP multiplayer retained.
- V14 asset archive contains all private optimized GLBs and per-horse metadata (copy into project root); actual new gear GLBs were not among these supplied archives. Original raw user assets remain private, not committed.
- Windows x64: Khuleg-Emerald-Gold-V14.exe. Automated tests cover five animated horse meshes, rider pelvis, river, scale, physics, progression and menu. Native Windows rendering and GPU FPS still require verification; this is an AAA-inspired playable draft, not a completed AAA product.

## V15 — Emerald Ultra Edition

- Actual Poly Haven CC0 scanned grass variants and rock mesh, plus 2K dirt, rock-ground and grass-path PBR diffuse/normal maps. Downloaded from the official API and checked against published MD5 hashes; see native/ASSET_CREDITS.md.
- Terrain and road are partitioned into 90 m cullable chunks; scenic grass uses instancing. Scanned rocks supplement existing collision-calibrated obstacles. Visual generation uses an independent random seed.
- Compatibility renderer remains default; optional restart into Vulkan Forward+ for high-quality shadows, ambient occlusion, indirect lighting and atmospheric fog. Graphics and audio preferences persist.
- Horse contact shadows, staggered gallop cycles, controller steering/acceleration, river slowdown for AI and player, and last-eight-second race replay without repeated rewards.
- All V14 horses, stable, progression, equipment and direct-IP multiplayer retained.
- Windows package: Khuleg-Emerald-Ultra-V15.exe; companion asset archive contains required GLBs and PBR textures. Headless verification does not establish native Windows GPU rendering or frame rate.

## V16 — Legacy of the Steppe

- Original illustrated main-menu key art, five track/chapter cards, five individual horse portraits, equipment illustrations and results gallery. The art is generated promotional illustration, not a representation of actual in-game GPU rendering.
- Story mode connects five existing career races to chapter descriptions and actual unlocks (top three finish). Cards respect locks; quick race has all tracks.
- Illustrated stable with functional horse selection, current XP and wallet, links to equipment purchasing and a switch to the live 3D horse preview. Existing training, purchase and equip logic remains authoritative.
- Skippable 15-second opening cinematic using four illustrated shots, pan/zoom, fades, Mongolian captions and the existing original instrumental score. Replay from the home screen. Race-specific illustrated loading screen shown during course construction.
- Live broadcast HUD with rank, clock, progress, route map, speed, stamina, warnings and selected horse portrait. Existing V15 gameplay and multiplayer retained.
- Windows x64: Khuleg-Legacy-V16.exe. Companion asset ZIP includes inherited GLBs and V16 artwork. Extract into repository root before packaging. Test: --v16-test. Headless verification only; Windows display/GPU testing, full-motion character cinematics and Steam release certification are not complete.

## V17 — Live Cinema Edition

- Replaces the V16 still-image opening with an 18-second live, skippable, four-shot 3D cinematic. The selected horse, mounted rider, rival horses, scenery, dust and hoof audio use the existing game assets and animation clips. Camera shots include a low tracking view, frontal view, broadside and aerial-style view. The cinematic restores menu transforms and visibility, does not advance the race or award currency.
- Removes generated promotional photographs from the main menu, HUD, track selection, loading and stable; the actual 3D landscape is visible behind the menu. Loading uses the real track name and status.
- Independent 3D stable showroom with physically lit platform, orbit by mouse drag, wheel zoom, rider toggle, and five actual selectable horse meshes. Saddle, bridle/reins and stirrups use the same geometry and materials as racing. Close-up tier preview is isolated from saved inventory; purchasing/equipping uses the existing wallet and ownership rules.
- Uses the previous V16 asset archive (GLBs unchanged); the V17 executable does not bundle the generated illustration set. No new third-party assets.
- Windows x64: Khuleg-Live-Cinema-V17.exe. Regression: --v17-test validates movement, animation, state restoration, actual showroom model and non-mutating equipment preview. Windows GPU rendering and visual fidelity still need native testing. This is an in-engine cinematic, not motion-capture or prerecorded video.

## V18 — Golden Mane Edition

- New original gold horse emblem and exact Cyrillic ХҮЛЭГ wordmark on main and secondary menus. No generated horse/gear photographs returned.
- Studio: actual five racing horse models with their native maps, dedicated coat shader with subtle antialiased micro-detail, four-sample MSAA, independently tuned key/fill/rim lights, brass inlay pedestal and isolated world. Optional SSAO/SSIL/glow only on Forward+. Full screen inspection, orbit with drag, wheel zoom, vertical camera angle, head/tack close-ups, idle/walk/trot/gallop preview and two lighting modes. Unmounted reins and stirrups rest on the horse instead of invisible rider limbs.
- Equipment preview remains separate from purchased inventory; show equipped tier and price in both layouts.
- Six persistent offline achievement milestones, per-track best finishing rank, cumulative obstacle clears, achievement panel in results and career progress badge. Existing saves migrate without changing wallet or previous best times.
- Includes all V17 live cinematic and previous V15/V16 gameplay. Windows executable: Khuleg-Golden-Mane-V18.exe.
- Headless regression verifies model/material selection, 4x MSAA setting, fullscreen, preview without charge, lighting mode, animation selection, achievement persistence. Native Windows rendering/FPS and commercial Steam certification are not yet verified; no claim of finished AAA production.

## V19 — Wild Steppe Edition

- New independent free-roam mode **ТАЛ НУТАГ / АЯЛАХ**. A bounded fictional 1,536 × 1,536 m (2.36 km²) landscape with 144 indexed terrain tiles, rolling valleys and ridges, riverbanks, marked shallow ford, textured dirt trail, actual supplied mountain and ger meshes, real scanned grass and rock instancing, and clustered pine trees. Nearby 64 m decorative cells are streamed in a 5 × 5 area and unloaded outside it. Deep river water is blocked; shallow ford slows the horse.
- Six named locations with persistent discovery (separate from career), live minimap, compass, speed/stamina and location HUD. W/Up to accelerate, S/Down to stop, A/D or arrows to steer, Shift boost, Space jump, V view, N daylight/evening, Esc menu. Exiting restores the race world without rewards or career changes.
- Improved existing authored horse/rider rig animation: stride-dependent playback with gait hysteresis, preserved normalized phase at gait changes, rider phase synchronized with horse, terrain-slope tilt, landing compression and existing rein/stirrup tracking. This is **not** a newly recorded motion-capture performance.
- Optional compatible GLB capture adapter: place licensed, in-place, already-retargeted `horse.glb` and/or `rider.glb` in the Godot user-data `motion/` directory. Expected clips: Idle, Walk, Trot, Gallop and Mounted_Idle, Mounted_Gallop. Rotational tracks are matched by exact bone name and compatible rest axes; root translation and mismatched tracks are discarded. A minimum matching-bone threshold prevents unsafe partial rigs. Existing authored clips remain the fallback. No third-party capture dataset is bundled.
- The Vienna Horse Data Collection (https://horse.cs.uni-bonn.de/vhdc-home.html) provides research kinematics under CC BY-SA 3.0; its sensor sequences are not game-ready rig clips. Professional synchronous equine and mounted-rider motion capture remains a production task requiring a licensed source and retargeting/validation.
- Windows x64: Khuleg-Wild-Steppe-V19.exe. Reuses V16 assets plus V18 logo. Automated regression --v19-test verifies world generation, streaming, horse animation, compatible rotation track conversion, exploration and career isolation. Native GPU visual quality/performance remains unverified.

## V20 — Legends of the Steppe

- The V19 open steppe now has six sequential expedition objectives, a marked current destination on the actual minimap, a 3D waypoint, distance and quest guidance. At a destination within 28 m, slow to below 1.8 m/s and press E (controller X). Successful objectives award one-time tokens and individual horse XP. Claim order and wallet/XP are stored in the same career save, and failed saves roll back the reward. Existing race progress and prior discoveries remain intact.
- Four actual rigged unmounted horses wander near the camps and pasture, with distance-based visibility/animation. No generated horse images or static substitute models.
- B cycles clear/cloudy/rain. Rain particles, fog, illumination, ambience and terrain wetness/roughness change together. N retains day/evening.
- P activates free orbit photo mode, freezes riding and hides the HUD; drag to orbit, wheel to zoom, P/Esc returns. F12 captures the rendered viewport to the game's user-data photos directory (requires a graphical runtime). Explorer controller steering, triggers, brake, jump, interaction and camera added.
- V20 preserves the V19 capture-ready compatibility adapter and authored animation, V18 showroom, campaign and multiplayer. No assertion of professional motion-capture recordings or finished AAA visuals.
- Windows build: Khuleg-Legends-V20.exe. Tests verify sequential and duplicate-reward rejection, save/readback, real location interaction, weather state, photo freeze, herd setup and state restoration. Native Windows rendering/FPS/photo capture still need manual verification.

## V21 — Realism Edition

- Restores the exact V20 package as the build base, preserving all models, PBR textures, quests, showroom, careers and prior network code. Build: `python native/build_showcase.py <path-to-Khuleg-Legends-V20.exe>`.
- Free-roam horse samples the actual 4 m terrain triangle surface rather than the continuous approximation; bounded two-support-hoof vertical stance correction and slope/turn lean make ground contact more consistent. These are authored-rig/stance approximations, not full motion capture or full IK.
- Four hoof-bone contact sampling with phase-based fallback, 96 reusable hoofprints, 8 pooled dust/mud/water impact emitters, and 12 water-ripple meshes. Hoof sounds follow contact events rather than a separate timer in exploration.
- G cycles walk/trot/gallop target speed; Shift remains boost. Wet grass/mud and shallow water affect grip, acceleration, speed, braking and stamina. Improved gait speed thresholds also apply to races and model showroom.
- Animated Fresnel-style river shading and shore foam; softened chase camera heading/focus tracking. Existing weather, photo mode, expedition and saves preserved.
- V21 headless tests verify actual triangle sampling, hoof-bone mapping, effect pool bounds, stamina, weather and return to menu. Graphical appearance and frame rate must still be checked on Windows hardware.

## V22 — Cinematic Graphics Edition

- Integrates the V21 technical artist kit into the running game rather than distributing detached example scripts. ACES exposure .95/white 6.5, warmer daylight, subtle blue aerial fog, SSAO and glow in Forward+, SSR and volumetric fog on High. High uses an 8192 directional shadow atlas in Forward+ and 96×96 volumetric fog resolution; Compatibility retains a lower-cost fallback. Select Settings → ULTRA · VULKAN, then High on a capable Windows GPU. Existing track/weather palettes and the original sky remain.
- Separate live SpringArm gameplay camera, FOV 70–92, steering roll, boost shake, mouse orbit and 2-second recenter. Real terrain and road triangle colliders plus obstacle proxy colliders use camera-only layer 16. Menu, countdown, replay and photo camera remain separate.
- Race HUD keeps actual rank, progress, rival markers, warnings, stamina, mini-map and reward data, with Tween-smoothed telemetry and lower-right circular speed/gait gauge. Boost activates edge speed-line shader.
- Positional 3D hoof Foley with speed-scaled pitch; synthesized heartbeat and breathing loops fade below 20 stamina. Exploration hoof events use the same spatial player (no duplicated timer). Source generator `native/generate_fatigue.py` creates original PCM loops.
- Build from V21: `python native/build_showcase.py <path-to-Khuleg-Realism-V21.exe>`. V22 smoke test verifies ACES, fog values, real collision bodies, SpringArm activation/FOV/roll/recenter, boost HUD and fatigue audio. Native Windows GPU rendering, FPS and audio quality still need device testing.

## V23 — Modern Mongolian Heritage

- Shared Godot Theme: #0D1117 glass, #F5A623 gold, white typography. StyleBoxFlat bevel/skew, thin borders, shadows and hover/press animation. A single full-screen BackBufferCopy provides mipmapped screen reads to the Frosted Glass shader. No external UI art required. Existing actual 3D horse/background and all menu actions retained.
- Main menu keeps the actual seven game sections, with primary race/horse entries first and staggered button slide/fade. Buttons use an attached reusable hover animator.
- Race HUD scene: genuine radial TextureProgressBar speed and stamina, low-stamina red pulse, thin ProgressBar with real competitor markers, race time top-left, live rank, mini-map, warn/boost and original speed-lines shader. `update_hud(speed_mps, stamina, rank, progress_0_to_1, seconds)` accepts actual telemetry. Existing race signals retained.
- Finish leaderboard displays recorded AI crossing time and actual player time/reward; opponents not yet finished are explicitly labeled ДУУСААГҮЙ, and unsupported online opponent times/rewards are not invented. Offline finish slow motion restores engine time-scale; online remains normal-speed. Retry/next race, replay and home buttons preserve existing handlers.
- Scene roots: `native/main_menu_v23.tscn` (runtime child construction in race.gd, stagger behavior in main_menu_v23.gd); `race_hud_v23.tscn` (derby_hud.gd); `finish_leaderboard_v23.tscn` (finish_board.gd). Main runtime tree: CanvasLayer → screen-copy + shared Theme root → MainMenu, submenu glass, RaceHUD (glass/track progress/radial speed/stamina/boost), FinishLeaderboard (centered glass, headers, scroll rows, actions). All inherit original game state.
- Build from V22: `python native/build_showcase.py <path-to-Khuleg-Cinematic-V22.exe>`. V23 regression verifies menu, theme, radial bars, low stamina pulse, real result rows and safe return. Window GPU blur/shader visual appearance and frame rate require native verification.

## V24 — Ultra Steppe Edition

- Select Settings → ULTRA · VULKAN to use Forward+ (Compatibility remains available). Balanced uses FSR2 at 77% render scale; High uses native resolution TAA, SDFGI (four cascades), SSIL, SSR and volumetric fog. FSR2 and standalone TAA are not stacked.
- High adds a procedural ray-marched 3D cloud density layer. Scanned grass receives wind animation, with denser slope/noise-filtered procedural vegetation and existing streaming. Forward+ uses GPU hoof splash/dust and exploration rain particles; CPU fallback remains.
- Three scanned 4K surface sets (diffuse and OpenGL normals) load on High; roughness remains shader-driven. Run `python native/download_v24_textures.py` to obtain verified source maps.
- Exploration includes bounded analytic two-bone hoof IK for planted feet, not full-body IK or motion capture.
- F10 exports the procedural terrain as a floating-point EXR heightmap and JSON metadata for Terrain3D migration. The native Terrain3D GDExtension itself is not bundled in the standalone EXE.
- Build from V23: `python native/build_showcase.py <path-to-Khuleg-Heritage-V23.exe>`. V24 headless checks passed for real textures, IK convergence, EXR export and world return. Windows Vulkan visuals and FPS require on-device testing.

## V25 — Hyper Realism

- Windows portable build includes the actual Terrain3D v1.0.2 native GDExtension DLL under `addons/terrain_3d/bin`, in addition to the standalone game EXE. Extract the whole archive. Select Settings → ULTRA · VULKAN, then enter exploration. The HUD identifies native Terrain3D versus fallback. The four native regions use a 4 m vertex spacing and clipmap LOD; gameplay/prop placement queries native heights. Compatibility retains the mesh backend and the race course retains its authored geometry.
- Actual public elevation tiles sampled near Khustai (47.78 N, 106.05 E): 385×385 float samples covering 1536×1536 m; original elevations 1387.94–1583.79 m, nominal 30 m source resampled to 4 m. The playable terrain is rebased/scaled and the river/landmarks are authored, not exact surveying data. `native/download_v25_dem.py` reproduces the data.
- Bounded four-limb rider IK against saddle-relative anchors and horse stance hoof IK (exploration and nearby racers), damped tail springs, ear secondary motion, effort-driven coat roughness and subtle stride surface flex. Existing rig has no separate mane bones, so full mane/cloth/muscle physics and full-body motion capture are not represented as complete.
- Animated cloud translation, gradual sun movement, persistent rain wetness/drying, native terrain roughness/darkening, muddy ground grip, hoofprint and particle changes; existing animated water and splash/ripple pool retained.
- FSR2 selectable 77%, 67%, 50%, or native 100%; no DLSS implementation. Terrain clipmap LOD, per-cell vegetation visibility range, ger occluder proxies, and near-racer IK distance budget. Occlusion is scoped to exploration and restored when exiting.
- Build from V24: `python native/build_showcase.py <path-to-Khuleg-Ultra-V24.exe>`; package: `python native/package_v25.py`. The official Terrain3D archive checksum is pinned, and third-party notices included.
- Godot 4.4.1 Linux headless native test loads actual GDExtension, creates four regions, validates sampled heights against source, wetness, rider IK and return. Native Windows Vulkan rendering, visuals and FPS still need hardware verification.

## V26–V28 — Living Mongolia
- Existing rig and four authored locomotion classes including an additional retimed, reduced-amplitude canter derived from the original gallop; bounded rider/hoof IK, tail and ears, subtle chest/coat breath, jaw and neck care pose. Mounted/dismounted interaction (not independent walking): stop, M; 1/2/3 to pet/feed/water. Persistent horse food/water/bond and needs reduce exploration speed when low. Separate individual hair, eye and anatomical muscle simulation not complete.
- Seven separate sampled DEM scenes: Khustai plus Orkhon, Khuvsgul, Gobi, Khentii, Altai, Khui Doloon Khudag; each 1.536 km square. F6 cycles regions, F7 cycles four seasonal palettes, N day/dusk/night, B weather (Gobi storm fog). Lake/cascade and Naadam landmarks are authored; regions retain the native Terrain3D backend on Forward+ and mesh fallback. Low-detail procedural sheep/goat/deer and flying birds, moving horse herds and campfire smoke. Original assets/rigs retained.
- Stable expands to 25 selectable adult roster entries (five existing individual base meshes with color/phenotype variations), plus five lineage slots. 360-degree model preview, temperament, food, water, bond and inherited training levels. Breed two adult entries for 45 tokens; grow foal with three 5-token care stages before selection. No replacement of existing horses or loss of saves. Offline gameplay upgrades do not give online speed advantages.
- Source assets for six new DEMs reproducible with `native/download_v28_dem.py` (region key/latitude/longitude; see included metadata). Build from V25 `python native/build_showcase.py <V25.exe>`; portable bundle `python native/package_v28.py`.
- Title identity update: actual engine boot splash uses provided RAINY.STUDIO PNG; script fades studio logo into the supplied title concept. Four functional hotspots (Play opens game modes, Settings opens settings, Achievements reads live profile, Quit exits) support mouse/keyboard. Correct public-domain national flag SVG is displayed separately in the title and on animated race-gate cloth, not baked into generated artwork. ESC on the game mode menu returns to the title.
