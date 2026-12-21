extends RefCounted
var races:=0
var wins:=0
var medals:=0
var tokens:=0
var best:Dictionary={}
var best_rank:Dictionary={}
var total_clears:int=0
var last_reward:=0
var expedition_stage:int=0
const EXPEDITION_REWARDS=[15,20,25,30,40,55]
var stable=preload("res://stable_profile.gd").new()
var starter_claimed:=false
func load_file(path:String="user://profile_v12.cfg")->void:
	var cfg:=ConfigFile.new()
	if cfg.load(path)!=OK or not cfg.has_section("profile"):
		cfg=ConfigFile.new()
		if cfg.load(path+".bak")==OK and cfg.has_section("profile"):
			pass
		elif FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak"):
			push_warning("Хадгалсан мэдээллийг уншиж чадсангүй")
			return
		else:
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
	var rankings=cfg.get_value("profile","best_rank",{})
	best_rank=rankings if rankings is Dictionary else {}
	total_clears=maxi(0,int(cfg.get_value("profile","total_clears",0)))
	expedition_stage=clampi(int(cfg.get_value("profile","expedition_stage",0)),0,EXPEDITION_REWARDS.size())
	stable.restore(cfg)
	starter_claimed=bool(cfg.get_value("stable","starter_claimed",false))
	if not starter_claimed and path=="user://profile_v12.cfg":
		tokens+=80
		starter_claimed=true
		save_file(path)
func finish(track:int,rank:int,seconds:float,collected:int,clears:int=0)->bool:
	races+=1
	if rank==1:wins+=1
	if rank<=3:medals+=1
	last_reward=maxi(0,collected)+(30 if rank==1 else (15 if rank<=3 else 5))
	tokens+=last_reward
	var key:=str(track)
	best_rank[key]=mini(int(best_rank.get(key,999)),rank)
	total_clears+=maxi(0,clears)
	var record:=not best.has(key) or seconds<float(best[key])
	if record:best[key]=seconds
	return record
func save_file(path:String="user://profile_v12.cfg")->int:
	var c:=ConfigFile.new()
	for key in ["races","wins","medals","tokens","best","best_rank","total_clears","expedition_stage"]:c.set_value("profile",key,get(key))
	stable.store(c)
	c.set_value("stable","starter_claimed",starter_claimed)
	var target:=ProjectSettings.globalize_path(path)
	var temp:=target+".tmp"
	var err:=c.save(temp)
	if err!=OK:return err
	var previous:=ConfigFile.new()
	if previous.load(target)==OK and previous.has_section("profile"):
		err=DirAccess.copy_absolute(target,target+".bak")
		if err!=OK:return err
	return DirAccess.rename_absolute(temp,target)


func achievements()->Array[Dictionary]:
	var all_gold=true
	for i in range(5):
		if int(best_rank.get(str(i),999))!=1:all_gold=false
	var xp_total=0
	for h in stable.horses:xp_total+=int(h.xp)
	return [
		{"title":"АНХНЫ УРАЛДААН","progress":mini(races,1),"goal":1},
		{"title":"ТҮРҮҮ ХҮЛЭГ","progress":mini(wins,1),"goal":1},
		{"title":"АЙРАГТ ТАВ","progress":mini(medals,5),"goal":5},
		{"title":"СААДНЫ МАСТЕР","progress":mini(total_clears,50),"goal":50},
		{"title":"УЯАЧ","progress":mini(xp_total,500),"goal":500},
		{"title":"УЛСЫН АВАРГА","progress":1 if all_gold else 0,"goal":1}
	]
func achievement_count()->int:
	var result=0
	for a in achievements():
		if a.progress>=a.goal:result+=1
	return result


# Claim sequential story objectives once. Wallet, XP and checkpoint share a save.
func claim_expedition(stage:int,horse_index:int,path:String="user://profile_v12.cfg")->int:
	if stage!=expedition_stage or stage<0 or stage>=EXPEDITION_REWARDS.size():return -1
	var reward:int=EXPEDITION_REWARDS[stage]
	var h:Dictionary=stable.horse(horse_index)
	var old_xp:int=h.xp
	tokens+=reward
	h.xp+=10+stage*5
	expedition_stage+=1
	if save_file(path)!=OK:
		expedition_stage-=1
		tokens-=reward
		h.xp=old_xp
		return -1
	return reward
