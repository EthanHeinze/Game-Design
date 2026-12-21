"""Post-processes Godot's exported index.html for static hosting:
serves index.wasm and index.pck from a gzipped, base64 .txt copy (inflated in the browser) and adds
page metadata."""
import sys

path = sys.argv[1]
html = open(path, encoding="utf-8").read()

shim = """<script>
// index.wasm and index.pck are shipped gzipped + base64 to stay under per-file size and type limits.
(() => {
	const realFetch = window.fetch.bind(window);
	window.fetch = (input, init) => {
		const url = typeof input === 'string' ? input : input.url;
		if (url && /index\\.(wasm|pck)(\\?|$)/.test(url)) {
			return realFetch(url.replace(/index\\.(wasm|pck)/, 'index.$1.gz.b64.txt'), init)
				.then((r) => (r.ok ? r.text() : Promise.reject(new Error('wasm fetch failed: ' + r.status))))
				.then((b64) => {
					const bin = atob(b64.trim());
					const bytes = new Uint8Array(bin.length);
					for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
					const body = new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'));
					return new Response(body, { status: 200, headers: { 'Content-Type': /wasm/.test(url) ? 'application/wasm' : 'application/octet-stream' } });
				});
		}
		return realFetch(input, init);
	};
})();
</script>
"""
meta = ('<meta name="claude:search" content="The Hollowing, a playable browser build of an original fantasy '
        'party deckbuilding roguelike. Lead heroes who share one deck across a three-act campaign map, fight '
        'hollowed enemies, then release or bind their spirits to add cards and shape the ending. Pixel-art '
        'cards on a swirling purple backdrop.">\n')

assert '<script src="index.js"></script>' in html
html = html.replace('<script src="index.js"></script>', shim + '\t\t<script src="index.js"></script>', 1)
html = html.replace('</title>', '</title>\n\t\t' + meta, 1)
open(path, "w", encoding="utf-8").write(html)
print("patched", path)
