#!/usr/bin/env python3
"""Export Stufe's Claude cloud sessions from a claude.ai data export into
docs/noit/ai/cloud/, redacted like the local session log (export.py).

Usage: python3 tool/ai_log/export_cloud.py <export>/claude_code_cloud <YYYY-MM-DD>
The date is the day of the download; it goes into every header. The folder is the unzipped `claude_code_cloud` part of the claude.ai export
(Settings -> Privacy -> Export data). It is not committed: it holds other,
personal sessions.
"""
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from export import OUT, redact  # noqa: E402

# The Stufe sessions in the 2026-12-03 export; the rest are a personal email
# digest. Names come from the channel and routine the sessions belong to.
SESSIONS = {
    'cse_018ge1m9G8kBCxgn5Ak5SxGt': 'Channel "German app visual testing": setup',
    'cse_018acFA46MSUJZhQjSJUeRKt': 'Channel "German app visual testing": run the app in an emulator',
    'cse_01UkUPE6mXZYLhEgCVE3P6U7': 'Routine "Daily app screenshots" (daily at 07:45 UTC)',
}
CLIP = 1500  # long tool inputs and outputs are cut; the export keeps them whole
# Tools that post to the channel: their input is the answer itself, kept whole.
WHOLE = {'reply', 'post_message', 'update_message'}


def clip(text):
    text = text if isinstance(text, str) else json.dumps(text, ensure_ascii=False)
    return text if len(text) <= CLIP else text[:CLIP] + f' […{len(text) - CLIP} chars cut]'


def block(c):
    kind = c.get('type')
    if kind == 'text' and c.get('text'):
        return c['text']
    if kind == 'tool_use':
        body = c.get('input') or ''
        if c.get('name') not in WHOLE:
            body = clip(body)
        elif not isinstance(body, str):
            body = json.dumps(body, ensure_ascii=False)
        return f"**Tool `{c.get('name')}`:**\n```\n{body}\n```"
    if kind == 'tool_result':
        body = c.get('content')
        if isinstance(body, list):
            body = '\n'.join(str(b.get('text', '')) for b in body if isinstance(b, dict))
        return f"**Result{' (error)' if c.get('is_error') else ''}:**\n```\n{clip(body or '')}\n```"
    return ''


def main(folder, date):
    rows = json.load(open(os.path.join(folder, 'channel_session_transcripts.json')))['claude_code_cloud']
    routines = json.load(open(os.path.join(folder, 'routines.json')))['claude_code_cloud']
    prompt = next((r['prompt'] for r in routines if r['name'] == 'Daily app screenshots'), '')
    out = os.path.join(OUT, 'cloud')
    os.makedirs(out, exist_ok=True)
    for sid, title in SESSIONS.items():
        mine = sorted((r for r in rows if r['session_id'] == sid), key=lambda r: r['created_at'])
        if not mine:
            continue
        lines = [f'# {title}', '',
                 f'Claude Code cloud session `{sid}`, {mine[0]["created_at"][:16]} to '
                 f'{mine[-1]["created_at"][:16]} UTC. Source: claude.ai data export of '
                 f'{date}, exported with `tool/ai_log/export_cloud.py`. Personal data '
                 'and secrets are replaced by placeholders. The model is not in the export.', '']
        if 'Routine' in title and prompt:
            lines += ['Routine prompt:', '', '> ' + redact(prompt), '']
        for r in mine:
            parts = [block(c) for c in r.get('content') or []]
            parts = [p for p in parts if p]
            if parts:
                lines += [f'## {r["created_at"][:16]} {r["role"]}', '', *parts, '']
        name = f'{mine[0]["created_at"][:10]}_{sid[4:12]}.md'
        with open(os.path.join(out, name), 'w') as f:
            f.write(redact('\n'.join(lines)))
        print(name, len(mine), 'rows')


if __name__ == '__main__':
    if len(sys.argv) != 3 or not re.fullmatch(r'\d{4}-\d{2}-\d{2}', sys.argv[2]):
        sys.exit(__doc__)
    main(*sys.argv[1:])
