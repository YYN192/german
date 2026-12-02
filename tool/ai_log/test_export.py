"""Self-check for tool/ai_log/export.py: python3 tool/ai_log/test_export.py"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from export import is_stufe, prompt_text, redact  # noqa: E402

# Personal data and secrets are replaced.
assert redact('mail me at a.b@example.com') == 'mail me at [EMAIL]'
assert redact('key sk-ant-api03-abcdefghijkl') == 'key [API_KEY]'
assert redact('storePassword=hunter2') == 'storePassword=[REDACTED]'
assert redact('call 0888 123 456') == 'call [PHONE]'
assert redact('call +359888123456') == 'call [PHONE]'
assert redact('ЕГН 0950101234') == 'ЕГН [ЕГН?]'  # 2009-10-01
assert redact('thread 3123456789 stays') == 'thread 3123456789 stays'  # month 23 is no ЕГН
assert redact('https://discord.com/api/webhooks/1/abc') == '[WEBHOOK_URL]'

# Only what the user typed is kept.
assert prompt_text('<system-reminder>x</system-reminder>') is None
assert prompt_text([{'type': 'tool_result', 'content': 'x'}]) is None
assert prompt_text('<command-name>/noit-grader</command-name>') == '/noit-grader'
assert prompt_text('hi <system-reminder>secret</system-reminder>') == 'hi'


def session(sid='aaaaaaaa', files=(), prompt='fix the build'):
    return {'id': sid, 'files': set(files), 'prompts': [('t', prompt)], 'replies': []}


assert is_stufe(session(files=['lib/main.dart']))
assert is_stufe(session(prompt='Stufe CI fails'))
assert not is_stufe(session(prompt='morning briefing for German class'))
assert not is_stufe(session('8ecd58f4', prompt='noit dates'))
print('ok')
