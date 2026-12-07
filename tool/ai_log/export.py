#!/usr/bin/env python3
"""Export Claude Code sessions on Stufe as evidence for НОИТ Приложение 5.

For every session it writes, under docs/noit/ai/:
  requests/<date>_<id8>.md  the user's prompts (redacted)
  outputs/<date>_<id8>.md   Claude's text replies and the files it changed
  meta/<date>_<id8>.json    dates, models, branches, commits in the period
and rebuilds sessions.md, the index that section В of the declaration cites.

  python3 tool/ai_log/export.py           export every session found
  python3 tool/ai_log/export.py --hook    export the one session named in
                                          the hook JSON on stdin (Stop hook)

Only prompts and reply text are kept; tool output, file contents and
injected context are dropped, and e-mails, phones, ЕГН-like numbers and
tokens are replaced with placeholders. Read the export before it is
submitted: redaction is pattern-based.
"""

import glob
import json
import os
import re
import subprocess
import sys

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(REPO, 'docs', 'noit', 'ai')
PROJECTS = os.path.expanduser('~/.claude/projects')
# Sessions started outside the repo folder that changed Stufe files.
EXTRA_SESSIONS = ['-Users-yavor/d0cf9556-e989-4b83-a64d-b53b82769d07.jsonl']
# The repo folder also holds personal sessions (school briefings, devices).
# A session counts as Stufe work if Claude changed a repo file or a prompt
# names the project; the rest are counted in the index but not exported.
KEYWORDS = ('stufe', 'german_learning_app', 'flutter', 'noit', 'ноит')
# Matched a keyword but are not Stufe work (school assistant setup, C++ demo,
# keyboard layout).
EXCLUDE_SESSIONS = ('8ecd58f4', '1fc5d9f7', '5add9ee5')

SKIP_PREFIXES = ('<system-reminder>', '<task-notification', '<side-sessions-event',
                 '<local-command-stdout', '<local-command-stderr', '<ci-monitor-event',
                 'Caveat: The messages below')
REDACTIONS = [
    (re.compile(r'[\w.+-]+@[\w-]+\.[\w.-]+'), '[EMAIL]'),
    (re.compile(r'\b(sk-ant-|sk-|ghp_|gho_|ghs_|github_pat_|xox[bp]-|AKIA|sbp_)[\w-]{10,}'), '[API_KEY]'),
    (re.compile(r'\beyJ[\w-]{10,}\.[\w-]{10,}\.[\w-]+'), '[TOKEN]'),
    (re.compile(r'(?i)(password|passwd|парола|secret|token)(\s*[:=]\s*)\S+'), r'\1\2[REDACTED]'),
    (re.compile(r'(\+359|\b0)[\s-]?8\d{2}[\s-]?\d{3}[\s-]?\d{3}\b'), '[PHONE]'),  # 08XX XXX XXX
    (re.compile(r'https://(\w+\.)?discord(app)?\.com/api/webhooks/\S+'), '[WEBHOOK_URL]'),
    # ЕГН: YYMMDD (month +20 for 1800s, +40 for 2000s) and 4 more digits
    (re.compile(r'(?<![\w.])\d\d(0[1-9]|1[0-2]|2[1-9]|3[0-2]|4[1-9]|5[0-2])(0[1-9]|[12]\d|3[01])\d{4}(?![\w.])'), '[ЕГН?]'),
]
REMINDER = re.compile(r'<system-reminder>.*?</system-reminder>', re.S)
COMMAND = re.compile(r'<command-name>(.*?)</command-name>.*?(?:<command-args>(.*?)</command-args>)?', re.S)


def redact(text):
    for pattern, repl in REDACTIONS:
        text = pattern.sub(repl, text)
    return text


def prompt_text(content):
    """The words the user typed, or None for injected or tool messages."""
    if isinstance(content, list):
        if any(b.get('type') == 'tool_result' for b in content):
            return None
        parts = []
        for b in content:
            if b.get('type') == 'text':
                parts.append(b['text'])
            elif b.get('type') == 'image':
                parts.append('[image attached]')
        content = '\n'.join(parts)
    if not isinstance(content, str):
        return None
    content = REMINDER.sub('', content).strip()
    if not content or content.startswith(SKIP_PREFIXES):
        return None
    m = COMMAND.search(content)
    if m and content.startswith('<command'):
        content = (m.group(1) + ' ' + (m.group(2) or '')).strip()
    return redact(content)


def rel(path):
    marker = 'german_learning_app/'
    return path.split(marker, 1)[1] if marker in path else None


def parse(path):
    s = {'id': os.path.basename(path)[:-6], 'title': None, 'models': set(), 'branches': set(),
         'entrypoints': set(), 'start': None, 'end': None, 'prompts': [], 'replies': [],
         'files': set()}
    with open(path, errors='replace') as f:
        for line in f:
            try:
                x = json.loads(line)
            except ValueError:
                continue
            ts = x.get('timestamp')
            if ts:
                s['start'] = min(s['start'] or ts, ts)
                s['end'] = max(s['end'] or ts, ts)
            if x.get('type') == 'custom-title':
                s['title'] = x.get('customTitle')
            if x.get('gitBranch'):
                s['branches'].add(x['gitBranch'])
            if x.get('entrypoint'):
                s['entrypoints'].add(x['entrypoint'])
            if x.get('isSidechain'):
                continue
            msg = x.get('message') or {}
            if x.get('type') == 'user' and not x.get('isMeta'):
                text = prompt_text(msg.get('content'))
                if text:
                    s['prompts'].append((ts, text))
            elif x.get('type') == 'assistant':
                if msg.get('model') and not msg['model'].startswith('<'):
                    s['models'].add(msg['model'])
                for b in msg.get('content') or []:
                    if b.get('type') == 'text' and b['text'].strip():
                        s['replies'].append((ts, redact(b['text'].strip())))
                    elif b.get('type') == 'tool_use' and b.get('name') in ('Edit', 'Write', 'MultiEdit', 'NotebookEdit'):
                        p = rel((b.get('input') or {}).get('file_path', ''))
                        if p:
                            s['files'].add(p)
    return s


def commits(start, end):
    if not start:
        return []
    out = subprocess.run(['git', '-C', REPO, 'log', '--branches', '--remotes=origin', f'--since={start}', f'--until={end}',
                          '--format=%h %s'], capture_output=True, text=True).stdout
    return out.splitlines()


def is_stufe(s):
    if s['id'][:8] in EXCLUDE_SESSIONS:
        return False
    if s['files']:
        return True
    # prompts only: school briefings mention НОИТ dates in their replies
    text = ' '.join(t for _, t in s['prompts']).lower()
    return any(k in text for k in KEYWORDS)


def write(s):
    if not s['prompts'] or not is_stufe(s):
        return False
    name = f"{s['start'][:10]}_{s['id'][:8]}"
    head = (f"# Session {s['id']}\n\n- Title: {s['title'] or '-'}\n"
            f"- Period (UTC): {s['start']} to {s['end']}\n"
            f"- Models: {', '.join(sorted(s['models'])) or 'not recorded'}\n"
            f"- Tool: Claude Code ({', '.join(sorted(s['entrypoints'])) or 'unknown'})\n"
            f"- Branches: {', '.join(sorted(s['branches'])) or '-'}\n\n")
    for sub in ('requests', 'outputs', 'meta'):
        os.makedirs(os.path.join(OUT, sub), exist_ok=True)
    with open(os.path.join(OUT, 'requests', name + '.md'), 'w') as f:
        f.write(head + '## Prompts\n\n')
        for ts, text in s['prompts']:
            f.write(f'### {ts}\n\n{text}\n\n')
    with open(os.path.join(OUT, 'outputs', name + '.md'), 'w') as f:
        f.write(head + '## Files changed by Claude\n\n')
        f.write(''.join(f'- `{p}`\n' for p in sorted(s['files'])) or 'None.\n')
        f.write('\n## Replies\n\n')
        for ts, text in s['replies']:
            f.write(f'### {ts}\n\n{text}\n\n')
    meta = {'id': s['id'], 'file': name, 'title': s['title'], 'start': s['start'], 'end': s['end'],
            'models': sorted(s['models']), 'branches': sorted(s['branches']),
            'prompts': len(s['prompts']), 'files_changed': sorted(s['files']),
            'commits_in_period': commits(s['start'], s['end'])}
    with open(os.path.join(OUT, 'meta', name + '.json'), 'w') as f:
        json.dump(meta, f, ensure_ascii=False, indent=1)
    return True


def index():
    rows = []
    for p in sorted(glob.glob(os.path.join(OUT, 'meta', '*.json'))):
        with open(p) as f:
            rows.append(json.load(f))
    # counted from the files on disk, so the hook run (one session) keeps it
    exported = {r['id'][:8] for r in rows}
    skipped = sum(os.path.basename(p)[:8] not in exported for p in all_sessions())
    lines = ['# AI usage log: agent sessions on Stufe', '',
             'Generated by `tool/ai_log/export.py` (run by a Claude Code Stop hook after every turn).',
             'Evidence for НОИТ Приложение 5, section В. Each row links the prompts',
             '(`requests/`), the replies and changed files (`outputs/`), and the',
             'commits made in that period (`meta/`). Other AI agents are added manually',
             'in the same format. Dates are UTC.', '',
             f'Sessions: {len(rows)}. Prompts: {sum(r["prompts"] for r in rows)}.'
             f' Not exported: {skipped} sessions in the same folders that were not about'
             ' Stufe (school, devices, other projects).', '',
             '| Start | Session | Title | Models | Prompts | Files | Commits | Records |',
             '|---|---|---|---|---|---|---|---|']
    for r in rows:
        title = (r['title'] or '-').replace('|', '/')
        lines.append(f"| {r['start'][:16].replace('T', ' ')} | `{r['id'][:8]}` | {title} | "
                     f"{', '.join(m.replace('claude-', '') for m in r['models']) or '-'} | {r['prompts']} | "
                     f"{len(r['files_changed'])} | {len(r['commits_in_period'])} | "
                     f"[prompts](requests/{r['file']}.md), [replies](outputs/{r['file']}.md) |")
    with open(os.path.join(OUT, 'sessions.md'), 'w') as f:
        f.write('\n'.join(lines) + '\n')


def all_sessions():
    paths = glob.glob(os.path.join(PROJECTS, '*german-learning-app', '*.jsonl'))
    paths += [os.path.join(PROJECTS, p) for p in EXTRA_SESSIONS]
    return [p for p in paths if os.path.exists(p)]


def main():
    if '--hook' in sys.argv:
        try:
            path = json.load(sys.stdin).get('transcript_path')
            if path and os.path.exists(path):
                write(parse(path))
                index()
        except Exception:  # never block a session over logging
            pass
        return
    for path in all_sessions():
        write(parse(path))
    index()


if __name__ == '__main__':
    main()
