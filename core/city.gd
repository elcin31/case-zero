extends RefCounted
const DIST = ["West End","The Docks","Downtown","Old Town","Iron District","North Hill"]
# Local addresses alternate between opposite sides of the street.
const SIGNS = [
["COLE • PI","RED LION","FLATS 16","PAWN","LAUNDRY","GROCER","DINER","FLATS 21","MOTEL","TAXI","RADIO","GARAGE","PRINT","TAILOR"],
["DEPOT 7","PORT AUTHORITY","FISH CO.","CABINS","CUSTOMS","PIER BAR","DEPOT 2","MARINE","FERRY","COLD STORE","YARD 8","ROPE","REEF","FUEL"],
["CHRONICLE","POLICE","CITY HALL","ARCHIVE","BANK","FORENSICS","GRAND HOTEL","COURT","TELECOM","CAFE","CAPITAL","TOWER","PLAZA","LAW"],
["LIBRARY","GREY • FILES","ST MARY","ANTIQUES","BOOKS","OLD INN","PHOTO","RECORDS","FLATS 8","TEA","BAKERY","CARDS","VINYL","CLOCKS"],
["BLACKWOOD","STEEL MILL","DORM 3","PAYROLL","UNION","WORKSHOP","RAIL","DEPOT 9","DISPATCH","CANTEEN","COAL","PLANT","ALLOY","WELD"],
["VILLA B","CLINIC","CLUB","MAYOR","GALLERY","MANOR","TRUST","BISTRO","SECURITY","LODGE","GARDEN","GATES","HILL","OAK"]]
const TYPES = [
"OBHLSSBHHB","WOSHOWWWOW","OPOAOLHOOB","AAASSHAAHB","WWHOAWWWOB","MLBMSMOBOM"]
const KEYS = ["Дверь|Door","Стол|Desk","Шкаф|Cabinet","Телефон|Phone","Выключатель|Switch","Сейф|Safe"]
const NAMES = ["Evelyn Morgan","Richard Hale","Victor Blackwood","Sarah Bennett","Lucas Reed","Margaret Whitmore","Thomas Grey","Nathan Brooks","Damien Cross"]
const AGES = [32,56,61,41,27,49,64,34,29]
const JOBS = ["Репортёр|Reporter","Начальник полиции|Police chief","Промышленник|Industrialist","Судмедэксперт|Pathologist","Бармен|Bartender","Мэр|Mayor","Детектив в отставке|Retired detective","Криминалист|Analyst","Сыщик|Investigator","Клерк|Clerk","Механик|Mechanic","Бухгалтер|Accountant","Курьер|Courier","Медсестра|Nurse","Охранник|Guard"]
const WORK = [28,29,56,33,1,30,43,49,78]
const FIRST = ["Sam","Alex","Robin","Joe","Kelly","Frank","Jean","June","Paul","Kim","Alan","Ivy"]
const LAST = ["Hill","Frost","Carter","Coleman","West","Swift","Finch","Swiftson","Ford","Miles"]
static func sign_at(id):
	return SIGNS[int(id/14)][int(id)%14]
static func address(id):
	return DIST[int(id/14)]+"   /   "+sign_at(id)
static func door(id):
	var n = int(id)%14
	return Vector3(-6.6 if n%2==0 else 6.6,0,[0,-14,14,-28,28,-42,42][int(n/2)])
static func resident(i):
	var work = WORK[i] if i<9 else (i%6)*14+int(i/6)%10
	return {"id":i,"name":NAMES[i] if i<9 else FIRST[i%12]+" "+LAST[int(i/12)],"job":i if i<9 else 9+i%6,"age":AGES[i] if i<9 else 20+i*17%51,"home":[2,7,17,34,50,51,58,75,77,79][i%10],"work":work,"trust":0,"memory":[],"temper":i%3,"balance":35+87*i%1500}
static func destination(p,minute,rain):
	var hour = (int(minute/60)-int(p.id)%3+24)%24
	if hour<7 or hour>=21: return int(p.home)
	if hour<16: return int(p.work)
	if rain or hour>18: return [1,19,37,51,65,72][int(p.work/14)]
	return [5,16,36,46,60,74][int(p.work/14)]
const BIOS=[
"Выросла над типографией. Хранит копии неопубликованных заметок. С Уордом спорила о праве на тайну источника.|Raised over a print shop. Keeps unpublished copy. Fought Ward over source protection.",
"Подписал отставку Коула. После истории с дочерью перестал записывать домашний телефон в справочники.|Signed Cole’s discharge. Keeps his home number unlisted after an incident with his daughter.",
"Унаследовал литейную. Платит за школьную столовую и выступает против независимых инспекций.|Inherited the foundry. Funds school meals and opposes outside inspectors.",
"Руководит ночной сменой лаборатории. Подшивает к отчётам даже отрицательные результаты.|Runs the night lab. Files even negative results.",
"Вырос в общежитии сталеваров. Принимает расписки вместо денег и помнит чужие долги.|Raised in mill housing. Accepts IOUs, remembers debts.",
"Победила на обещании сохранить рабочие места. Считает остановку завода приговором городу.|Elected on jobs. Believes closing the mill would kill the town.",
"Делал копии заявлений, пока полиция не ввела учёт бумаги. Теперь ищет семьи заявителей.|Copied statements until the department began counting paper. Now traces the families.",
"Ушёл из полиции после спора о подлинности накладной. Сравнивает шрифты и печати.|Left the police after a dispute over an invoice. Compares fonts and seals.",
"Бывший охранник Trust. Работает на себя, но старые коллеги всё ещё звонят по ночам.|Former Trust guard. Works alone but still takes late calls from old colleagues."]
