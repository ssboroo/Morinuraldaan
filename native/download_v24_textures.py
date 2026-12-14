import subprocess,json,hashlib,concurrent.futures,pathlib
out=pathlib.Path(__file__).resolve().parent/"assets"/"v24"
out.mkdir(parents=True,exist_ok=True)
def one(asset):
 j=json.loads(subprocess.check_output(["curl","-fLsS","--retry","2","--max-time","60","https://api.polyhaven.com/files/"+asset]))
 for channel,alias in [("Diffuse","diff"),("nor_gl","normal")]:
  if channel not in j:
   print(asset,j.keys());continue
  d=j[channel]["4k"]["jpg"];p=out/(("path" if asset=="grass_path_2" else asset)+"_"+alias+".jpg")
  r=subprocess.check_output(["curl","-fLsS","--retry","2","--max-time","120",d["url"]])
  assert hashlib.md5(r).hexdigest()==d["md5"]
  p.write_bytes(r);print(asset,channel,len(r),flush=True)
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as ex:list(ex.map(one,["rock_ground","dirt","grass_path_2"]))
