extends Node
## Autoload: cài đặt, lưu tiến độ, âm thanh, font dùng chung.
const SAVE := "user://save.json"
var best := {}
var sens := 1.0
var vol := 0.8
var voc := 1.0          # âm lượng lồng tiếng
var gi := true          # đồ hoạ cao: ánh sáng gián tiếp, phản chiếu
var soft := false      # giảm hù doạ + chớp sáng
var web := OS.has_feature("web")      # bản chạy trên trình duyệt
var bot := ""          # --bot=<phòng>: tự chơi để kiểm thử
var shots := ""        # --shots=<thư mục>
var f_body: Font = preload("res://fonts/BeVietnamPro-Regular.ttf")
var f_bold: Font = preload("res://fonts/BeVietnamPro-SemiBold.ttf")
var f_hand: Font = preload("res://fonts/PatrickHand-Regular.ttf")
var f_title: Font = preload("res://fonts/PlayfairDisplay.ttf")
var _cache := {}
var _mus: Array[AudioStreamPlayer] = []
var _cur := ""
var _loops := {}
var _noi: AudioStreamPlayer      # giọng đang nói

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bot="): bot = a.substr(6)
		if a.begins_with("--shots="): shots = a.substr(8)
	# Nhạc và tiếng khóc đi qua kênh "Nen", tự nhỏ lại khi có người nói ở kênh "Thoai".
	for b in ["Thoai", "Nen"]:
		AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	var cp := AudioEffectCompressor.new(); cp.threshold = -34; cp.ratio = 4; cp.attack_us = 30000; cp.release_ms = 500; cp.sidechain = "Thoai"
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Nen"), cp)
	var ch := AudioEffectHardLimiter.new(); ch.ceiling_db = -.8; AudioServer.add_bus_effect(0, ch)      # sấm + sập cửa cùng lúc không bị vỡ tiếng
	_noi = AudioStreamPlayer.new(); _noi.bus = "Thoai"; _noi.process_mode = PROCESS_MODE_PAUSABLE; add_child(_noi)
	for i in 2:
		var p := AudioStreamPlayer.new(); p.bus = "Nen"; p.volume_db = -60; add_child(p); _mus.append(p)
	if FileAccess.file_exists(SAVE) and bot == "":
		var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if d is Dictionary:
			best = d.get("best", {}); sens = d.get("sens", 1.0); vol = d.get("vol", .8); voc = d.get("voc", 1.0); soft = d.get("soft", false); gi = d.get("gi", true)
	apply_vol()

func apply_vol() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(vol, .0001)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Thoai"), linear_to_db(maxf(voc, .0001)))
	if bot != "": AudioServer.set_bus_mute(0, true)

func save() -> void:
	if bot != "": return
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"best": best, "sens": sens, "vol": vol, "voc": voc, "soft": soft, "gi": gi}))

func stream(n: String, loop := false) -> AudioStream:
	var k := n + str(loop)
	if not _cache.has(k):
		var s: AudioStreamWAV = load("res://audio/%s.wav" % n)
		if loop:
			s = s.duplicate(); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate)
		_cache[k] = s
	return _cache[k]

func sfx(n: String, db := 0.0, pitch := 1.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream(n); p.pitch_scale = pitch
	if n.begins_with("cry"): p.bus = "Nen"
	p.volume_db = db - (9.0 if soft and n in ["scare", "scream", "stinger", "bang", "thunder"] else 0.0)
	add_child(p); p.play(); p.finished.connect(p.queue_free)
	return p

## Tắt dần một tiếng đang phát (tiếng khóc trước khi nhân vật cất lời...).
func im(p: AudioStreamPlayer, time := .6) -> void:
	if not is_instance_valid(p): return
	var t := create_tween(); t.tween_property(p, "volume_db", -60, time); t.tween_callback(p.queue_free)

## Lồng tiếng: audio/thoai/<md5 của "người nói|câu">.ogg, tạo bằng CongCu/long_tieng. Trả về độ dài (giây), 0 nếu câu chưa có tiếng.
func co_tieng(who: String, s: String) -> String: return "res://audio/thoai/%s.ogg" % (who + "|" + s).md5_text().left(12)
func noi(who: String, s: String) -> float:
	_noi.stop(); var f := co_tieng(who, s)
	if not ResourceLoader.exists(f): return 0.0
	_noi.stream = load(f); _noi.volume_db = 0; _noi.play(); return _noi.stream.get_length()
func thoi_noi() -> void: _noi.stop()

func note(midi: int, db := -4.0) -> void: sfx("piano_c5", db, pow(2, (midi - 72) / 12.0))

func loop_on(n: String, db := -8.0) -> void:
	if _loops.has(n): return
	var p := AudioStreamPlayer.new(); p.stream = stream(n, true); p.volume_db = db; p.bus = "Nen"; add_child(p); p.play(); _loops[n] = p
func loop_off(n: String) -> void:
	if _loops.has(n): _loops[n].queue_free(); _loops.erase(n)
func stop_all() -> void:
	_noi.stop()
	for k in _loops.keys(): loop_off(k)
	for c in get_children():
		if c is AudioStreamPlayer and not c in _mus and c != _noi: c.queue_free()

func music(n: String, db := -10.0, fade := 2.0) -> void:
	if n == _cur: return
	_cur = n
	var old := _mus[0]; var nw := _mus[1]; _mus = [nw, old]
	create_tween().tween_property(old, "volume_db", -60, fade)
	if n != "":
		nw.stream = stream(n, true); nw.volume_db = -40; nw.play()
		create_tween().tween_property(nw, "volume_db", db, fade * .6)

func fmt(s: float) -> String: return "%02d:%02d" % [int(s) / 60, int(s) % 60]

## So sánh đáp án chữ không phân biệt dấu/hoa thường/khoảng trắng.
func plain(s: String) -> String:
	var src := "àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ"
	var dst := "aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd"
	var o := ""
	for c in s.to_lower():
		var i := src.find(c)
		if i >= 0: c = dst[i]
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"): o += c
	return o
