extends RefCounted

static func path(slot):
	return "user://case_%s.json" % slot

static func read_file(file):
	if not FileAccess.file_exists(file):
		return {}
	var handle = FileAccess.open(file,FileAccess.READ)
	if not handle: return {}
	var checksum = handle.get_line()
	var data = handle.get_buffer(handle.get_length()-handle.get_position()).get_string_from_utf8()
	if checksum != data.sha256_text(): return {}
	var state = JSON.parse_string(data)
	if typeof(state) != TYPE_DICTIONARY or state.get("version") != 1: return {}
	return normalize(state)

static func load_slot(slot):
	var state = read_file(path(slot))
	return read_file(path(slot)+".bak") if state.is_empty() else state

static func save(slot,state):
	var file = path(slot)
	var tmp = file+".new"
	state.saved = Time.get_datetime_string_from_system(false,true)
	var data = JSON.stringify(state)
	var handle = FileAccess.open(tmp,FileAccess.WRITE)
	if not handle: return false
	handle.store_line(data.sha256_text())
	handle.store_string(data)
	handle.flush()
	handle.close()
	if read_file(tmp).is_empty(): return false
	if not read_file(file).is_empty():
		if DirAccess.rename_absolute(file,file+".bak") != OK: return false
	return DirAccess.rename_absolute(tmp,file) == OK

# JSON numbers arrive as floats. IDs must retain integer equality in arrays.
static func normalize(value):
	if value is Dictionary:
		for key in value: value[key] = normalize(value[key])
	elif value is Array:
		for i in value.size(): value[i] = normalize(value[i])
	elif value is float and value==floor(value): return int(value)
	return value
