"""Sample public Terrain Tiles near Khustai into a 385x385 metre-referenced grid."""
import concurrent.futures, math, pathlib, tempfile, subprocess, json
from PIL import Image
import numpy as np
import sys
root=pathlib.Path(__file__).resolve().parent/'assets/v28'
root.mkdir(exist_ok=True,parents=True)
region,lat,lon=sys.argv[1],float(sys.argv[2]),float(sys.argv[3])
z=14
px=(lon+180)/360*2**z*256
py=(1-math.asinh(math.tan(math.radians(lat)))/math.pi)/2*2**z*256
spacing=math.cos(math.radians(lat))*40075016/(256*2**z)
x=np.arange(385)*4-768
xx,yy=np.meshgrid(px+x/spacing,py+x/spacing)
tx,ty=np.floor(xx/256).astype(int),np.floor(yy/256).astype(int)
xmin,xmax=tx.min(),tx.max(); ymin,ymax=ty.min(),ty.max()
mosaic=np.zeros(((ymax-ymin+1)*256,(xmax-xmin+1)*256),dtype=np.float32)
def load(coords):
    a,b=coords
    with tempfile.TemporaryDirectory() as tmp:
        p=pathlib.Path(tmp)/'tile.png'
        subprocess.run(['curl','-fsSL','--retry','2','--max-time','45','-o',str(p),f'https://s3.amazonaws.com/elevation-tiles-prod/terrarium/{z}/{a}/{b}.png'],check=True)
        rgb=np.asarray(Image.open(p).convert('RGB')).astype(np.float32)
        return a,b,rgb[:,:,0]*256+rgb[:,:,1]+rgb[:,:,2]/256-32768
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    for a,b,h in pool.map(load,[(a,b) for a in range(xmin,xmax+1) for b in range(ymin,ymax+1)]):
        mosaic[(b-ymin)*256:(b-ymin+1)*256,(a-xmin)*256:(a-xmin+1)*256]=h
xx-=xmin*256; yy-=ymin*256
ix=np.floor(xx).astype(int); iy=np.floor(yy).astype(int)
ix=np.clip(ix,0,mosaic.shape[1]-2); iy=np.clip(iy,0,mosaic.shape[0]-2)
u=xx-ix; v=yy-iy
h=(mosaic[iy,ix]*(1-u)+mosaic[iy,ix+1]*u)*(1-v)+(mosaic[iy+1,ix]*(1-u)+mosaic[iy+1,ix+1]*u)*v
h.astype('<f4').tofile(root/(region+'_dem.f32'))
meta={'center_lat':lat,'center_lon':lon,'spacing_m':4,'width':385,'height':385,'actual_elevation_min_m':float(h.min()),'actual_elevation_max_m':float(h.max()),'source_pixel_spacing_m':spacing,'source':'https://registry.opendata.aws/terrain-tiles/','tile_zoom':z,'tile_bounds':[int(xmin),int(ymin),int(xmax),int(ymax)]}
(root/(region+'_dem.json')).write_text(json.dumps(meta,indent=2))
print(meta)
