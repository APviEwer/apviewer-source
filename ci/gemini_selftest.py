"""Self-test of TW Translate's Gemini request (official API, key from repo secret GEMINI_TEST_KEY).
Mirrors TWCloud.h: model discovery + ranking, object-shaped request, echo check. Prints translations only."""
import json, os, re, sys, time, urllib.request
KEY = os.environ.get("GEMINI_TEST_KEY", "").strip()
if not KEY: sys.exit("GEMINI_TEST_KEY secret is not set")
BASE = "https://generativelanguage.googleapis.com/v1beta/models"
def call(url, body=None):
    req = urllib.request.Request(url, data=json.dumps(body).encode() if body else None,
                                 headers={"x-goog-api-key": KEY, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r: return r.status, json.load(r)
    except urllib.error.HTTPError as e: return e.code, json.loads(e.read() or b"{}")
st, js = call(BASE + "?pageSize=200")
names = [m["name"].split("/", 1)[1] for m in js.get("models", []) if "generateContent" in m.get("supportedGenerationMethods", [])]
bad = ("image", "tts", "audio", "live", "embed", "thinking", "exp", "computer", "native", "robotics", "8b")
flash = [n for n in names if n.startswith("gemini-") and "flash" in n and not any(b in n for b in bad)]
ver = lambda n: float((re.search(r"gemini-(\d+(?:\.\d+)?)", n) or [0, 0])[1])
flash.sort(key=lambda n: ("preview" in n, "lite" not in n, -ver(n), len(n)))
print("available flash models:", flash)
seg = ["Defense just doesn't scale. Resistances help when it comes to mobs elemental effects. However bosses don't give a shit and your defense or resistance",
       "Also it's probably better to try and get dodge/block to a reasonable amount",
       "Or just abandon Thorn at that point? if it is just a leveling build its fine, I just wondered if I missed a scaling tool or item",
       "Skills, coins and difficulties wiped. Still level 90 with equipment.",
       "Please restart the app to apply the update.", "设置已保存，请检查网络连接。"]
target = "繁體中文（台灣）"
rules = open(sys.argv[1], encoding="utf-8").read() if len(sys.argv) > 1 else f"把每個片段翻譯成「{target}」，使用台灣用語。"
ask = f"{rules}\n以下是要翻譯的內容（JSON）。請回傳 JSON 物件，欄位 translations 是「{target}」譯文陣列，長度 {len(seg)}，與 source_segments 一一對應：\n" + json.dumps({"source_segments": seg}, ensure_ascii=False)
body = {"systemInstruction": {"parts": [{"text": rules}]}, "contents": [{"role": "user", "parts": [{"text": ask}]}],
        "generationConfig": {"temperature": 0.2, "responseMimeType": "application/json",
                             "responseSchema": {"type": "OBJECT", "properties": {"translations": {"type": "ARRAY", "items": {"type": "STRING"}}}, "required": ["translations"]}}}
for model in flash[:3]:
    t = time.time(); st, js = call(f"{BASE}/{model}:generateContent", body); dt = time.time() - t
    if st != 200: print(f"\n== {model}: HTTP {st} {js.get('error', {}).get('message', '')[:200]}"); continue
    text = "".join(p.get("text", "") for p in js["candidates"][0]["content"]["parts"] if not p.get("thought"))
    out = json.loads(text).get("translations", [])
    echo = sum(a.strip() == b.strip() for a, b in zip(seg, out))
    print(f"\n== {model}: {dt:.1f}s, {len(out)}/{len(seg)} segments, unchanged={echo}")
    for o in out: print("  ->", o)
