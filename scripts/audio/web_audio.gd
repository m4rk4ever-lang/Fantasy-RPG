class_name WebAudio
extends RefCounted
## Safari-proof sound for the web build (owner: "geluid werkt echt niet", 15-11-2026).
## The browser's own Web Audio plays pre-rendered files from ./audio/ (see tools/export_web_audio.gd).
## The AudioContext is created and resumed inside the user's first click or key press, which is what
## Safari requires. Godot's own audio stays silent on the web; AudioDirector mirrors into this.

const JS := """
window.vsAudio = (function () {
	var A = { ctx: null, master: null, buses: {}, buf: {}, loops: {}, files: [], muted: false };
	function bus(name) {
		if (!A.buses[name]) { var g = A.ctx.createGain(); g.connect(A.master); A.buses[name] = g; }
		return A.buses[name];
	}
	function load(id, file) {
		fetch('audio/' + file).then(function (r) { return r.arrayBuffer(); }).then(function (d) {
			A.ctx.decodeAudioData(d, function (b) { A.buf[id] = b; }, function () {});
		}).catch(function () {});
	}
	function unlock() {
		var C = window.AudioContext || window.webkitAudioContext;
		if (!C) return;
		if (!A.ctx) {
			A.ctx = new C();
			A.master = A.ctx.createGain();
			A.master.connect(A.ctx.destination);
			var s = A.ctx.createBufferSource();
			s.buffer = A.ctx.createBuffer(1, 1, 22050);
			s.connect(A.master);
			s.start(0);
			A.files.forEach(function (f) { load(f[0], f[1]); });
		}
		if (A.ctx.state !== 'running') A.ctx.resume();
	}
	['pointerdown', 'mousedown', 'touchend', 'keydown', 'click'].forEach(function (e) {
		window.addEventListener(e, unlock, true);
		document.addEventListener(e, unlock, true);
	});
	return {
		setFiles: function (json) { A.files = JSON.parse(json); },
		ready: function () { return !!(A.ctx && A.ctx.state === 'running'); },
		play: function (id, vol, rate, busName) {
			if (!A.ctx || !A.buf[id] || A.ctx.state !== 'running') return;
			var s = A.ctx.createBufferSource(); s.buffer = A.buf[id]; s.playbackRate.value = rate;
			var g = A.ctx.createGain(); g.gain.value = vol;
			s.connect(g); g.connect(bus(busName)); s.start(0);
		},
		loop: function (key, id, vol, rate, busName) {
			if (!A.ctx || !A.buf[id] || A.ctx.state !== 'running') return;
			var L = A.loops[key];
			if (L && L.id !== id) { try { L.src.stop(); } catch (e) {} L = null; }
			if (!L) {
				var s = A.ctx.createBufferSource(); s.buffer = A.buf[id]; s.loop = true;
				var g = A.ctx.createGain(); g.gain.value = 0;
				s.connect(g); g.connect(bus(busName)); s.start(0);
				L = A.loops[key] = { id: id, src: s, gain: g };
			}
			L.gain.gain.setTargetAtTime(vol, A.ctx.currentTime, 0.05);
			L.src.playbackRate.value = rate;
		},
		stop: function (key) {
			var L = A.loops[key];
			if (L) { try { L.src.stop(); } catch (e) {} delete A.loops[key]; }
		},
		bus: function (name, vol) { if (A.ctx) bus(name).gain.value = vol; },
		mute: function (m) { if (A.master) A.master.gain.value = m ? 0 : 1; }
	};
})();
"""

static var _on: bool = false


static func enabled() -> bool:
	return _on


## Installs the JS engine and tells it which files to fetch. Returns false outside the web build.
static func setup(ids: Array) -> bool:
	if not OS.has_feature("web"):
		return false
	JavaScriptBridge.eval(JS, true)
	var files: Array = []
	for id: String in ids:
		files.append([id, "combat.mp3" if id == "combat" else "%s.wav" % id])
	JavaScriptBridge.eval("window.vsAudio.setFiles(%s)" % JSON.stringify(JSON.stringify(files)), true)
	_on = true
	return true


static func ready() -> bool:
	return _on and bool(JavaScriptBridge.eval("window.vsAudio.ready()", true))


static func play(id: String, vol: float, rate: float, bus_name: String) -> void:
	JavaScriptBridge.eval("window.vsAudio.play('%s', %f, %f, '%s')" % [id, vol, rate, bus_name], true)


static func loop(key: String, id: String, vol: float, rate: float, bus_name: String) -> void:
	JavaScriptBridge.eval("window.vsAudio.loop('%s', '%s', %f, %f, '%s')" % [key, id, vol, rate, bus_name], true)


static func stop(key: String) -> void:
	JavaScriptBridge.eval("window.vsAudio.stop('%s')" % key, true)


static func bus(bus_name: String, vol: float) -> void:
	JavaScriptBridge.eval("window.vsAudio.bus('%s', %f)" % [bus_name, vol], true)


static func mute(m: bool) -> void:
	JavaScriptBridge.eval("window.vsAudio.mute(%s)" % ("true" if m else "false"), true)
