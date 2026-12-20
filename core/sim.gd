extends RefCounted
signal changed(event)
var s = {"version":1,"chapter":0,"time":1330,"district":0,"room":0,"x":0.0,"z":3.0,"yaw":0.0,"cash":160,"rep":0,"ledger":[],"cases":{},"npcs":{},"flags":{},"items":[0,2,3,6,7],"skills":[0,0,0,0,0,0,0],"points":1,"active":"c0","seed":1,"ending":""}

const City = preload("res://core/city.gd")
func _init():
	for i in 120: s.npcs[str(i)] = City.resident(i)
func weather():
	return [1,2,0,3,1,0,4][int((s.time-1330)/180)%7]
func present():
	var ids = []
	var focus = witness()
	for p in s.npcs.values():
		var id = int(p.id)
		var dest = City.destination(p,s.time,weather() in [1,3,4])
		var walking = int(s.time+p.id*7)%60<17
		if id==focus:
			dest = int(p.work)
			walking = false
		if (walking and s.room<0 and int(dest/14)==s.district) or (not walking and dest==s.room):
			ids.append(id)
	return ids
const Story = preload("res://core/story.gd")
const Jobs = preload("res://core/contracts.gd")
const Gen = preload("res://core/generator.gd")
const SKILLS = ["Дедукция|Deduction","Наблюдательность|Observation","Психология|Psychology","Красноречие|Eloquence","Криминалистика|Forensics","Самообладание|Composure","Скрытность|Stealth"]
const ITEMS = ["Фотоаппарат|Camera","Диктофон|Recorder","Блокнот|Notebook","Фонарик|Flashlight","Лупа|Lens","Перчатки|Gloves","Папка|Folder","Пейджер|Pager","Набор криминалиста|Field kit","Ключ №7|Key 7","Кофеварка|Coffee machine"]
const PRICES = [0,45,0,0,24,18,0,0,120,0,90]
func file(id=""):
	if id=="": id = s.active
	var num = int(id.substr(1))
	if id.begins_with("s"): return Jobs.get_job(num)
	if id.begins_with("e"): return Gen.generate(num)
	return Story.FILES[num]
func witness():
	return file()[4]
func current():
	if not s.cases.has(s.active):
		s.cases[s.active] = {"clues":{},"cards":[],"links":[],"analysed":false,"answer":-1,"offset":[0,0],"zoom":1.0,"talk":false}
	return s.cases[s.active]
func record(id,info,source):
	var c = current()
	if c.clues.has(id): return
	c.clues[id] = {"text":info,"source":source,"time":s.time,"location":s.room,"witness":witness(),"confidence":0 if id=="W" else 1}
	pin(id+"   "+source,info)
func pin(title,body):
	var cards = current().cards
	var i = cards.size()
	cards.append({"title":title,"body":body,"x":35+240*(i%4),"y":38+157*int(i/4)})
func money(delta,reason):
	s.cash += delta
	s.ledger.push_front([s.time,delta,reason])
func advance(minutes):
	var old = int(s.time/1440)
	s.time += minutes
	if int(s.time/1440)>old: money(-mini(25,s.cash),"Аренда|Rent")
func ending(choice):
	var errors = 0
	var depth = 0
	var trust = 0
	for i in 10:
		var c = s.cases["c"+str(i)]
		if c.analysed or c.clues.has("V"): depth += 1
		if i<9 and c.answer!=Story.FILES[i][12]: errors+=1
	for i in 9: trust+=s.npcs[str(i)].trust
	if choice==2: return "Silence"
	if s.cases.c8.answer!=0 or errors>=3: return "False Verdict"
	if choice==3 and depth>=3 and trust>=0: return "Redemption"
	if choice==0 and depth>=4 and trust>=3 and errors==0: return "Truth"
	return "Justice"
func can_close():
	var c = current()
	return c.answer<0 and c.clues.has("A") and c.clues.has("B") and (witness()<0 or c.clues.has("W"))
func command(op,arg=null):
	var result = apply(op,arg)
	if result: changed.emit({"action":op,"value":arg,"at":s.time})
	return result
func apply(op,arg):
	var c = current()
	var f = file()
	match op:
		"travel":
			if arg not in range(84) or int(arg)%14>=10: return false
			advance(15)
			s.room = -1
			s.flags.erase("dark")
			s.district = int(arg/14)
			var pos = City.door(arg)
			s.z = pos.z
			s.x = signf(pos.x)*4.85
			s.yaw = -signf(pos.x)*PI/2
		"door":
			if arg>=0:
				if s.room>=0 or int(arg/14)!=s.district or int(arg)%14>=10: return false
				s.room = arg
				s.x = 0.
				s.z = 3.64
				s.yaw = 0.
			elif s.room>=0:
				var p = City.door(s.room)
				s.room = -1
				s.x = signf(p.x)*5.59
				s.z = p.z
				s.yaw = signf(p.x)*PI/2
			else: return false
			s.flags.erase("dark")
		"inspect":
			if arg not in [1,2]: return false
			if s.room!=f[1+arg]: return false
			var key = "A" if arg==1 else "B"
			var info = f[4+arg]
			if arg==2 and f.size()>13: info = "Бюро пропусков  "+f[13]+"|Pass records  "+f[13]
			record(key,info,City.sign_at(s.room))
			if s.active=="c0" and arg==1 and not 9 in s.items: s.items.append(9)
		"talk","pressure","present","persuade":
			if arg not in present(): return false
			var p = s.npcs[str(arg)]
			var key = s.active+op
			if op=="persuade" and s.skills[3]<1: return false
			if op=="present" and not c.clues.has("A") and not c.clues.has("B"): return false
			if key not in p.memory:
				p.memory.append(key)
				p.trust += {"pressure":-2 if not s.skills[5] else -1,"present":1,"talk":0,"persuade":1}[op]
			if arg==witness():
				c.talk = true
				if op in ["present","pressure","persuade"]:
					record("W",f[8],p.name)
		"vault":
			if not s.active.begins_with("c") or s.chapter==0 or s.room!=f[3]: return false
			var vault=Story.VAULTS[s.chapter]
			if c.clues.has("V") or not c.clues.has("B"): return false
			if s.chapter==1 and not 9 in s.items: return false
			if arg!=vault[1]:
				advance(10)
				return false
			record("V",vault[2],City.sign_at(s.room))
			if not s.skills[6] and not s.flags.get("gloves",false) and weather()!=3:
				s.rep-=1
			s.points+=1
		"analyse":
			if c.analysed or not c.clues.has("A"): return false
			if s.room not in [33,49] and not 8 in s.items: return false
			advance(15 if s.skills[4] else 45)
			c.analysed = true
			record("L",f[9],"LAB")
		"answer":
			if not can_close() or arg not in range(f[11].size()): return false
			c.answer = arg
			if s.active=="c9":
				s.ending = ending(arg)
				return true
			var good = arg==f[12]
			money(115 if good else 10,f[0])
			s.rep += 2 if good else -1
			s.points += 1 if good else 0
			if s.active.begins_with("s"): s.npcs[str(witness())].trust += 1 if good else -1
			if s.active.begins_with("c"): s.chapter += 1
			if s.ending:
				s.seed+=1
				while s.cases.has("e"+str(int(s.seed))): s.seed+=1
				s.active="e"+str(int(s.seed))
			else: s.active = "c"+str(int(s.chapter))
			current()
		"select":
			if not s.chapter or typeof(arg)!=TYPE_STRING: return false
			if arg.begins_with("s"):
				if arg.substr(1).to_int() not in range(Jobs.JOBS.size()): return false
			elif arg!="endless" and arg!="c"+str(int(s.chapter)): return false
			if arg=="endless":
				if not s.cases.has("e"+str(int(s.seed))) or s.cases["e"+str(int(s.seed))].answer>=0: s.seed+=1
				arg = "e"+str(int(s.seed))
			if s.cases.has(arg) and s.cases[arg].answer>=0: return false
			s.active = arg
			current()
		"buy":
			if arg in s.items or PRICES[arg]<=0 or s.cash<PRICES[arg]: return false
			money(-PRICES[arg],ITEMS[arg])
			s.items.append(arg)
		"skill":
			if s.points<1 or s.skills[arg]>0: return false
			s.skills[arg]=1
			s.points-=1
		"light":
			if s.flags.has("dark"): s.flags.erase("dark")
			else: s.flags.dark=true
		"wait": advance(arg)
		"note": pin(arg[0],arg[1])
		"link":
			if arg[0]==arg[1]: return false
			arg.sort()
			if arg in c.links: c.links.erase(arg)
			else: c.links.append(arg)
		_: return false
	return true

func accepts(id,clue):
	if not current().clues.has(clue): return false
	if id!=witness() or not s.active.begins_with("c"): return true
	return clue==("B" if s.active in ["c2","c3","c5","c6","c7"] else "A")

func totals():
	# Units are dollars. Debits to the project and credits to its contractor balance.
	var opening = 52000
	var allocations = 6
	var delivered = 4
	var rate = 8000
	var payment = rate*allocations
	var gap = payment-delivered*rate
	return [opening,payment,opening-payment,rate*delivered,gap*60/100,gap*40/100]
