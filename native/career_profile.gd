extends RefCounted
var races:=0
var wins:=0
var medals:=0
var tokens:=0
var best:Dictionary={}
var last_reward:=0
var stable=preload("res://stable_profile.gd").new()
var starter_claimed:=false
func load_file(path:String="user://profile_v12.cfg")->void:
	var cfg:=ConfigFile.new()
	if cfg.load(path)!=OK:
		if path=="user://profile_v12.cfg":
			tokens=80
			starter_claimed=true
			save_file(path)
		return
	races=clampi(int(cfg.get_value("profile","races",0)),0,1000000)
	wins=clampi(int(cfg.get_value("profile","wins",0)),0,races)
	medals=clampi(int(cfg.get_value("profile","medals",0)),0,races)
	tokens=maxi(0,int(cfg.get_value("profile","tokens",0)))
	var value=cfg.get_value("profile","best",{})
	best=value if value is Dictionary else {}
	stable.restore(cfg)
	starter_claimed=bool(cfg.get_value("stable","starter_claimed",false))
	if not starter_claimed and path=="user://profile_v12.cfg":
		tokens+=80
		starter_claimed=true
		save_file(path)
func finish(track:int,rank:int,seconds:float,collected:int)->bool:
	races+=1
	if rank==1:wins+=1
	if rank<=3:medals+=1
	last_reward=maxi(0,collected)+(30 if rank==1 else (15 if rank<=3 else 5))
	tokens+=last_reward
	var key:=str(track)
	var record:=not best.has(key) or seconds<float(best[key])
	if record:best[key]=seconds
	return record
func save_file(path:String="user://profile_v12.cfg")->int:
	var c:=ConfigFile.new()
	for key in ["races","wins","medals","tokens","best"]:c.set_value("profile",key,get(key))
	stable.store(c)
	c.set_value("stable","starter_claimed",starter_claimed)
	return c.save(path)
