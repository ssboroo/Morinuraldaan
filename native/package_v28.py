"""Create portable Windows build with the pinned upstream Terrain3D DLL."""
import hashlib, pathlib, subprocess, sys, tempfile, zipfile
root=pathlib.Path(__file__).resolve().parent
dist=root.parent/'dist'
url='https://github.com/TokisanGames/Terrain3D/releases/download/v1.0.2-stable/Terrain3D_v1.0.2-stable.zip'
digest='a071850250ec5e596aa54da61c01d75768774eb379ee997584d426a45f4884a2'
name='addons/terrain_3d/bin/libterrain.windows.release.x86_64.dll'
exe=dist/'Khuleg-Living-V28.exe'
assert exe.exists()
output=pathlib.Path(sys.argv[2]) if len(sys.argv)>2 else dist/'Khuleg-Living-V28-Windows-x64.zip'
output.parent.mkdir(parents=True,exist_ok=True)
with tempfile.TemporaryDirectory() as temp:
    p=pathlib.Path(sys.argv[1]) if len(sys.argv)>1 else pathlib.Path(temp)/'terrain.zip'
    if len(sys.argv)==1:subprocess.run(['curl','-fL','--max-time','180','-o',str(p),url],check=True)
    assert hashlib.sha256(p.read_bytes()).hexdigest()==digest,'Terrain3D release checksum mismatch'
    with zipfile.ZipFile(p) as src:
        with zipfile.ZipFile(output,'w',zipfile.ZIP_DEFLATED,compresslevel=3,allowZip64=True) as out:
            out.write(exe,exe.name)
            out.writestr(name,src.read(name))
            out.write(root/'addons/terrain_3d/LICENSE.txt','addons/terrain_3d/LICENSE.txt')
            out.write(root/'V28_README.txt','README.txt')
            out.write(root/'ASSET_CREDITS.md','ASSET_CREDITS.md')
            out.write(root/'assets/v25/khustai_dem.json','DEM_METADATA/khustai_dem.json')
            for meta in (root/'assets/v28').glob('*.json'):out.write(meta,'DEM_METADATA/'+meta.name)
print(output)
