"""Post-processes Godot's exported index.html for static hosting:
serves index.wasm and index.pck from gzipped, base64 .txt parts (inflated in the browser), wakes the sound on
the first tap, gives the game's Music a way to unpack songs in the background, and adds page metadata."""
import glob
import json
import os
import sys

path = sys.argv[1]
html = open(path, encoding="utf-8").read()
folder = os.path.dirname(path)
parts = {f: len(glob.glob(os.path.join(folder, f"index.{f}.gz.b64.*.txt"))) for f in ("wasm", "pck")}
assert all(parts.values()), parts

shim = """<script>
// index.wasm and index.pck are shipped gzipped + base64 to stay under per-file size and type limits.
(() => {
	const parts = PARTS;
	const realFetch = window.fetch.bind(window);
	const part = (kind, n) => realFetch(`index.${kind}.gz.b64.${n}.txt`)
		.then((r) => (r.ok ? r.text() : Promise.reject(new Error(`index.${kind} part ${n} failed: ${r.status}`))))
		.then((b64) => {
			const bin = atob(b64.trim());
			const bytes = new Uint8Array(bin.length);
			for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
			return bytes;
		});
	window.fetch = (input, init) => {
		const url = typeof input === 'string' ? input : input.url;
		const kind = url && (/index\\.(wasm|pck)(\\?|$)/.exec(url) || [])[1];
		if (kind) {
			return Promise.all(Array.from({ length: parts[kind] }, (_, n) => part(kind, n))).then((all) => {
				const body = new Blob(all).stream().pipeThrough(new DecompressionStream('gzip'));
				return new Response(body, { status: 200, headers: { 'Content-Type': kind === 'wasm' ? 'application/wasm' : 'application/octet-stream' } });
			});
		}
		return realFetch(input, init);
	};
})();
// Browsers keep sound off until the player touches the page, and phones switch it off again after a call or
// a trip to another app. So wake it on every kind of tap; it costs nothing when sound is already on.
(() => {
	const contexts = [];
	for (const name of ['AudioContext', 'webkitAudioContext']) {
		const Real = window[name];
		if (!Real) continue;
		window[name] = class extends Real {
			constructor(...args) {
				super(...args);
				contexts.push(this);
			}
		};
	}
	const wake = () => {
		for (const c of contexts) if (c.state !== 'running' && c.state !== 'closed') c.resume().catch(() => {});
	};
	for (const type of ['touchend', 'pointerup', 'mousedown', 'click', 'keydown']) window.addEventListener(type, wake, true);
	// No music from a page nobody is looking at.
	document.addEventListener('visibilitychange', () => {
		if (!document.hidden) wake();
		else for (const c of contexts) if (c.state === 'running') c.suspend().catch(() => {});
	});
})();
// Godot would unpack a song on the spot, and the game would stand still meanwhile. The browser does it in the
// background. scripts/ui/music.gd calls this, and falls back on Godot for anything that failed.
window.gameMusic = (() => {
	const failed = new Set();
	const dropped = new Set();
	return {
		decode(id, b64) {
			const bytes = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
			Promise.resolve().then(() => window.godotAudio().ctx.decodeAudioData(bytes.buffer)).then((audioBuffer) => {
				if (dropped.delete(id)) return;
				window.godotAudio().Sample.create({ id, audioBuffer }, {
					loopBegin: 0, loopEnd: 0, loopMode: 'forward', numberOfChannels: audioBuffer.numberOfChannels, sampleRate: audioBuffer.sampleRate,
				});
			}).catch(() => failed.add(id));
		},
		failed: (id) => failed.has(id),
		forget(id) {
			const sample = window.godotAudio().Sample.getSampleOrNull(id);
			if (sample) sample.clear();
			else if (!failed.delete(id)) dropped.add(id);
		},
	};
})();
</script>
""".replace("PARTS", json.dumps(parts))
meta = ('<meta name="claude:search" content="The Hollowing, a playable browser build of an original fantasy '
        'party deckbuilding roguelike. Lead heroes who share one deck across a three-act campaign map, fight '
        'hollowed enemies, then release or bind their spirits to add cards and shape the ending. Hand-painted '
        'storybook scenery and characters.">\n')

assert '<script src="index.js"></script>' in html
html = html.replace('<script src="index.js"></script>', shim + '\t\t<script src="index.js"></script>', 1)
html = html.replace('</title>', '</title>\n\t\t' + meta, 1)
open(path, "w", encoding="utf-8").write(html)

# Three small changes to Godot's own script. The page can reach its mixer. A sound that is played is shared, not
# copied, which for music would be tens of megabytes each time. And the browser itself loops what should loop; Godot
# waits to be told that a sound has ended and starts it again, so layers would drift apart.
engine = os.path.join(folder, "index.js")
js = open(engine, encoding="utf-8").read()
for old, new in [
    ("var GodotAudio={", "globalThis.godotAudio=()=>GodotAudio;var GodotAudio={"),
    ("getAudioBuffer(){return this._duplicateAudioBuffer()}", "getAudioBuffer(){return this._audioBuffer}"),
    ("this._source.buffer=this.getSample().getAudioBuffer();this._addEndedListener();", "this._source.buffer=this.getSample().getAudioBuffer();"
        "this._source.loop=this.loopMode==='forward';this._addEndedListener();"),
]:
    assert js.count(old) == 1, old
    js = js.replace(old, new)
open(engine, "w", encoding="utf-8").write(js)
print("patched", path)
