"""Build the blind listening page build/tts_research/listen.html.

Self-contained: every clip is embedded as Ogg Opus 32 kbps (data URI).
Per test item the page shows the German text and what to listen for, and
the clips of all options in a per-item random order labelled 1..N, so
names stay hidden. Yavor rates "Correct" and "Natural" 1-5 per clip.
Progress is kept in localStorage; the summary (per hidden option, then
revealed) can be copied and pasted back.

Usage (repo root):
  build/tts_research/venv_eval/bin/python build/tts_research/make_listen.py opt1 opt2 ...
  (no args: every folder in renders/)
"""
import base64
import json
import random
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def opus_b64(wav: Path) -> str:
    out = subprocess.run(
        ["ffmpeg", "-loglevel", "error", "-i", str(wav), "-ac", "1", "-ar", "48000",
         "-c:a", "libopus", "-b:a", "32k", "-f", "ogg", "-"],
        check=True, capture_output=True,
    ).stdout
    return base64.b64encode(out).decode()


def main() -> None:
    items = json.loads((ROOT / "testset.json").read_text())
    opts = sys.argv[1:] or sorted(p.name for p in (ROOT / "renders").iterdir() if p.is_dir())
    rng = random.Random(20261002)
    # Hidden codes so the page source does not reveal names next to clips.
    # Codes are pinned in listen_codes.json so ratings saved in the browser
    # stay valid when options are added later.
    cf = ROOT / "listen_codes.json"
    codes = json.loads(cf.read_text()) if cf.exists() else {}
    for o in rng.sample(opts, len(opts)):
        if o not in codes:
            codes[o] = f"V{len(codes) + 1:02d}"
    cf.write_text(json.dumps(codes, indent=1))
    data = []
    for it in items:
        clips = []
        for o in opts:
            wav = ROOT / "renders" / o / f"{it['id']}.wav"
            if wav.exists():
                clips.append({"code": codes[o], "src": "data:audio/ogg;base64," + opus_b64(wav)})
        rng.shuffle(clips)
        data.append({"id": it["id"], "text": it["text"], "kind": it["kind"],
                     "check": it["check"], "slow": bool(it.get("slow")), "clips": clips})
    # The code->name key is obfuscated (base64) so it is not read by accident.
    key = base64.b64encode(json.dumps({v: k for k, v in codes.items() if k in opts}).encode()).decode()
    html = TEMPLATE.replace("__DATA__", json.dumps(data)).replace("__KEY__", key)
    (ROOT / "listen.html").write_text(html)
    print(f"listen.html: {len(items)} items x {len(opts)} options, "
          f"{(ROOT / 'listen.html').stat().st_size / 1e6:.1f} MB")


TEMPLATE = r"""<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Stufe voice test</title>
<style>
:root{--bg:#f7f5f0;--card:#fff;--ink:#1d1d1b;--muted:#6b6862;--line:#e3dfd6;--acc:#2f5d50;--sel:#2f5d50;--selink:#fff}
@media (prefers-color-scheme:dark){:root{--bg:#161614;--card:#21201d;--ink:#eeebe4;--muted:#a19d94;--line:#36342f;--acc:#8cc4b3;--sel:#8cc4b3;--selink:#10201b}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.45 system-ui,-apple-system,"Segoe UI",sans-serif}
main{max-width:860px;margin:0 auto;padding:16px}
h1{font-size:1.4rem;margin:.2em 0}.muted{color:var(--muted)}
.card{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:14px 16px;margin:14px 0}
.de{font-size:1.5rem;font-weight:600}.tag{font-size:.8rem;border:1px solid var(--line);border-radius:99px;padding:1px 8px;margin-left:6px;color:var(--muted)}
table{width:100%;border-collapse:collapse;margin-top:8px}td,th{padding:6px 4px;border-top:1px solid var(--line);text-align:left;vertical-align:middle}
button{font:inherit;border:1px solid var(--line);background:transparent;color:var(--ink);border-radius:8px;padding:4px 9px;cursor:pointer;min-width:34px;min-height:34px}
button.on{background:var(--sel);color:var(--selink);border-color:var(--sel)}button.play{font-weight:600}
.r{white-space:nowrap}.bar{position:sticky;top:0;background:var(--bg);padding:8px 0;border-bottom:1px solid var(--line);z-index:2;display:flex;gap:10px;align-items:center;flex-wrap:wrap}
textarea{width:100%;min-height:220px;font:13px/1.4 ui-monospace,Menlo,monospace;background:var(--card);color:var(--ink);border:1px solid var(--line);border-radius:8px;padding:8px}
@media (max-width:600px){.r button{min-width:30px;padding:3px 6px}td{padding:5px 2px}}
</style></head><body><main>
<h1>Stufe voice test (blind)</h1>
<p class="muted">For each German item, play every numbered clip. Order and labels change per item, so you cannot tell which engine is which.
Rate <b>Correct</b> (is every sound right for a learner? 1 = wrong sound, 5 = exactly right) and <b>Natural</b> (1 = robotic, 5 = like a person).
Skip anything you are unsure about. Progress is saved in this browser. When done, press <b>Show summary</b> and paste the text back to Claude.</p>
<div class="bar"><span id="prog"></span><button id="sum">Show summary</button><button id="reset">Reset</button></div>
<div id="items"></div>
<div class="card" id="out" hidden><h2>Summary</h2><textarea id="txt" readonly></textarea></div>
</main>
<script>
const DATA=__DATA__, KEY="__KEY__";
const S=(()=>{try{return JSON.parse(localStorage.getItem('stufe-listen')||'{}')}catch(e){return{}}})();
const save=()=>{try{localStorage.setItem('stufe-listen',JSON.stringify(S))}catch(e){}};
let cur=null;
function rateRow(k,dim){const td=document.createElement('td');td.className='r';
 for(let v=1;v<=5;v++){const b=document.createElement('button');b.textContent=v;b.setAttribute('aria-label',dim+' '+v);
  if(S[k]&&S[k][dim]===v)b.classList.add('on');
  b.onclick=()=>{S[k]=S[k]||{};S[k][dim]=S[k][dim]===v?undefined:v;save();[...td.children].forEach(x=>x.classList.toggle('on',S[k][dim]===+x.textContent));prog()};td.append(b)}
 return td}
const root=document.getElementById('items');
DATA.forEach(it=>{const c=document.createElement('section');c.className='card';
 c.innerHTML=`<div><span class="de" lang="de">${it.text}</span><span class="tag">${it.kind}${it.slow?' · slow':''}</span></div><div class="muted">Listen for: ${it.check}</div>`;
 const t=document.createElement('table');t.innerHTML='<tr><th>Clip</th><th>Correct</th><th>Natural</th></tr>';
 it.clips.forEach((cl,i)=>{const k=it.id+'|'+cl.code;const tr=document.createElement('tr');const td=document.createElement('td');
  const b=document.createElement('button');b.className='play';b.textContent='▶ '+(i+1);b.setAttribute('aria-label','Play clip '+(i+1));
  b.onclick=()=>{if(cur){cur.pause()}cur=new Audio(cl.src);cur.play()};td.append(b);tr.append(td,rateRow(k,'c'),rateRow(k,'n'));t.append(tr)});
 c.append(t);root.append(c)});
function prog(){const total=DATA.reduce((a,it)=>a+it.clips.length,0);const done=Object.values(S).filter(v=>v&&(v.c||v.n)).length;
 document.getElementById('prog').textContent=`${done} / ${total} clips rated`}
prog();
document.getElementById('reset').onclick=()=>{if(confirm('Clear all ratings?')){for(const k in S)delete S[k];save();location.reload()}};
document.getElementById('sum').onclick=()=>{const names=JSON.parse(atob(KEY));const agg={};
 for(const [k,v] of Object.entries(S)){if(!v)continue;const [id,code]=k.split('|');const kind=(DATA.find(d=>d.id===id)||{}).kind;
  const a=agg[code]=agg[code]||{c:[],n:[],low:[]};if(v.c){a.c.push(v.c);if(v.c<=2)a.low.push(id)}if(v.n)a.n.push(v.n)}
 const m=x=>x.length?(x.reduce((p,q)=>p+q,0)/x.length).toFixed(2):'-';
 let s='STUFE LISTENING RESULTS '+new Date().toISOString().slice(0,10)+'\noption | correct (n) | natural (n) | items rated <=2 correct\n';
 Object.entries(agg).sort((a,b)=>m(b[1].c)-m(a[1].c)).forEach(([code,a])=>{s+=`${names[code]||code} | ${m(a.c)} (${a.c.length}) | ${m(a.n)} (${a.n.length}) | ${a.low.join(' ')}\n`});
 s+='\nRAW '+JSON.stringify(S);
 document.getElementById('txt').value=s;document.getElementById('out').hidden=false;document.getElementById('out').scrollIntoView()};
</script></body></html>
"""

if __name__ == "__main__":
    main()
