extends RefCounted
## Per-horse progression and three independently purchased equipment slots.
const COUNT:=30
const CATALOG:=25
const TEMPERAMENTS=["ТАЙВАН","ЭРЧТЭЙ","ТЭСВЭРТЭЙ","СЭРЭМЖТЭЙ","ЗОРИГТОЙ"]
const STATS:=["ХУРД","ТЭСВЭР","ҮСРЭЛТ","ЖОЛООДЛОГО"]
const SLOTS:=["ЭМЭЭЛ","ХАЗААР","ДӨРӨӨ"]
const GEARS:=[["Энгийн эмээл","Хөх торгон эмээл","Алтан хээт эмээл"],["Арьсан хазаар","Улаан гоёлт хазаар","Алтан чимэгт хазаар"],["Төмөр дөрөө","Мөнгөн дөрөө","Алтан дөрөө"]]
var horses:Array[Dictionary]=[]
var selected:=0
func _init()->void:
	for i in range(COUNT):
		horses.append({"name":"","xp":0,"races":0,"wins":0,"levels":[0,0,0,0],"owned":[0,0,0],"equipped":[0,0,0],"hunger":100.0,"thirst":100.0,"bond":0,"parents":[],"growth":3 if i<CATALOG else 0})
func restore(cfg:ConfigFile)->void:
	selected=clampi(int(cfg.get_value("stable","selected",0)),0,COUNT-1)
	for i in range(COUNT):
		var d=cfg.get_value("stable","horse_"+str(i),{})
		if not d is Dictionary:continue
		var h:=horses[i]
		h.name=str(d.get("name","")).strip_edges().substr(0,24)
		for k in ["xp","races","wins"]:h[k]=clampi(int(d.get(k,0)),0,10000000)
		for k in ["levels","owned","equipped"]:
			var arr=d.get(k,[])
			if arr is Array:
				for j in range(mini(arr.size(),h[k].size())):
					h[k][j]=clampi(int(arr[j]),0,5 if k=="levels" else 2)
		for j in range(3):h.equipped[j]=mini(h.equipped[j],h.owned[j])
		for k in ["hunger","thirst"]:h[k]=clampf(float(d.get(k,100.0)),0,100)
		h.bond=clampi(int(d.get("bond",0)),0,100)
		var parents=d.get("parents",[])
		if i>=CATALOG and parents is Array and parents.size()==2 and int(parents[0])>=0 and int(parents[0])<i and int(parents[1])>=0 and int(parents[1])<i:
			h.parents=[int(parents[0]),int(parents[1])]
			h.growth=clampi(int(d.get("growth",0)),0,3)
	if not available(selected):selected=0
func store(cfg:ConfigFile)->void:
	cfg.set_value("stable","selected",selected)
	for i in range(COUNT):cfg.set_value("stable","horse_"+str(i),horses[i])
func horse(i:int)->Dictionary:return horses[clampi(i,0,COUNT-1)]
func record(i:int,rank:int,clears:int)->int:
	var h:=horse(i)
	var xp:=20+(20 if rank==1 else (10 if rank<=3 else 0))+mini(20,maxi(0,clears)*2)
	h.xp+=xp
	h.races+=1
	if rank==1:h.wins+=1
	return xp
func training_cost(i:int,stat:int)->int:return 12+int(horse(i).levels[stat])*10
func train(i:int,stat:int,wallet:int)->int:
	if stat<0 or stat>=4:return -1
	var h:=horse(i)
	var lv:int=h.levels[stat]
	if lv>=5 or h.xp<lv*30:return -1
	var price:=training_cost(i,stat)
	if wallet<price:return -1
	h.levels[stat]+=1
	return price
func gear_cost(slot:int,tier:int)->int:return [0,20,48][clampi(tier,0,2)]+slot*3 if tier>0 else 0
func equip(i:int,slot:int,tier:int,wallet:int)->int:
	if slot<0 or slot>=3 or tier<0 or tier>2:return -1
	var h:=horse(i)
	var price:=0
	if h.owned[slot]<tier:
		if tier!=h.owned[slot]+1:return -1
		price=gear_cost(slot,tier)
		if wallet<price:return -1
		h.owned[slot]=tier
	h.equipped[slot]=tier
	return price


func available(i:int)->bool:
	return i>=0 and i<COUNT and (i<CATALOG or (horses[i].parents.size()==2 and horses[i].growth>=3))
func temperament(i:int)->String:return TEMPERAMENTS[i%5]
func care(i:int,action:int)->bool:
	if not available(i) or action<0 or action>2:return false
	var h=horse(i)
	match action:
		0:h.bond=mini(100,h.bond+3)
		1:h.hunger=minf(100,h.hunger+22)
		2:h.thirst=minf(100,h.thirst+28)
	return true
func breed(a:int,b:int,wallet:int)->int:
	if a==b or not available(a) or not available(b) or wallet<45:return -1
	for i in range(CATALOG,COUNT):
		if horses[i].parents.is_empty():
			if a>=i or b>=i:return -1
			var h=horses[i]
			h.parents=[a,b]
			h.name="Унага %02d"%(i-CATALOG+1)
			h.growth=0
			for j in range(4):h.levels[j]=mini(1,int((horse(a).levels[j]+horse(b).levels[j])/2))
			return i
	return -1
func raise_foal(i:int,wallet:int)->bool:
	if i<CATALOG or i>=COUNT or wallet<5:return false
	var h=horse(i)
	if h.parents.size()!=2 or h.growth>=3:return false
	h.growth+=1
	return true
