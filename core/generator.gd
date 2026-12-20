extends RefCounted
const City = preload("res://core/city.gd")
const CRIMES = [
["Убийство|Murder","ударил сторожа|struck the guard","свидетель кражи|witness to theft"],
["Исчезновение|Disappearance","вывез беглеца|drove away the runaway","убежище за деньги|paid shelter"],
["Кража|Theft","вынес кассу|took the till","долг в баре|bar debt"],
["Мошенничество|Fraud","обналичил чужой чек|cashed a stolen check","просрочка по кредиту|late loan"],
["Шантаж|Blackmail","забрал выкуп|collected ransom","деньги на побег|escape funds"],
["Коррупция|Corruption","получил откат|took a kickback","тендер на ремонт|repair tender"],
["Подлог|Forgery","заменил завещание|replaced a will","наследство|inheritance"],
["Шпионаж|Espionage","снял чертежи|copied blueprints","контракт конкурента|rival contract"],
["Страховая афера|Insurance fraud","поджёг архив|set the archive on fire","страховая выплата|insurance payout"],
["Семейная тайна|Family secret","спрятал письмо|hid the letter","спор об опеке|custody dispute"]]
static func truth(key):
	var rng = RandomNumberGenerator.new()
	rng.seed = key
	var a = rng.randi_range(0,5)*14+rng.randi_range(0,9)
	var b = (int(a/14)+rng.randi_range(1,5))%6*14+rng.randi_range(0,9)
	var start = rng.randi_range(9,115)
	var people = [City.resident(start).name,City.resident(start+1).name,City.resident(start+2).name]
	var culprit = rng.randi_range(0,2)
	var mark = rng.randi_range(110,790)
	var codes = [mark,mark+7,mark+13]
	var hour = rng.randi_range(10,21)
	return {"scene":a,"archive":b,"names":people,"codes":codes,"criminal":culprit,"guard":rng.randi_range(0,8),"hour":hour,"category":key%10,"time":[hour*60+2,hour*60+9,hour*60+15]}
static func generate(key):
	var t = truth(key)
	var c = CRIMES[t.category]
	var evidence = "%02d:09   #%s / #%s" % [t.hour,t.codes[t.criminal],t.codes[(t.criminal+1)%3]]
	var list = ""
	for i in 3: list += "  #%s %s" % [t.codes[i],t.names[i]]
	var alibi = "%s  %02d:02 – %02d:15" % [t.names[(t.criminal+1)%3],t.hour,t.hour]
	return [c[0],"Кто "+c[1].split("|")[0]+"? Мотив — "+c[2].split("|")[0]+".|Who "+c[1].split("|")[1]+"? Motive: "+c[2].split("|")[1]+".",t.scene,t.archive,t.guard,"Один из двух личных пропусков на плёнке принадлежит виновнику. "+evidence+"|One of these two personal passes on film belongs to the culprit. "+evidence,"Бюро пропусков|Pass records", "Я видел только одного из них.|I saw only one of them.","Был со мной в другом конце города: "+alibi+"|With me across town: "+alibi,"Пропуска не передавались. Время сверено.|No pass sharing. Times verified.","Кто это был?|Who did it?",t.names,t.criminal,list]
static func validate(key):
	var t = truth(key)
	var f = generate(key)
	if f[2]==f[3] or f[2]%14>=10 or f[3]%14>=10 or f[4] not in range(9): return false
	if not (t.time[0]<t.time[1] and t.time[1]<t.time[2]): return false
	var candidates = []
	for i in 3:
		if not f[13].contains("#%d %s"%[t.codes[i],f[11][i]]): return false
		if f[5].contains("#%d"%t.codes[i]) and not f[8].contains(f[11][i]): candidates.append(i)
	return candidates==[f[12]]
