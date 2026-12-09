"""Self-check for tool/ai_log/export_cloud.py: python3 tool/ai_log/test_export_cloud.py"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from export_cloud import block  # noqa: E402

long = {'text': 'x' * 5000}
# Channel replies stay whole; command inputs are still cut.
assert 'chars cut' not in block({'type': 'tool_use', 'name': 'reply', 'input': long})
assert 'x' * 5000 in block({'type': 'tool_use', 'name': 'reply', 'input': long})
assert 'chars cut' in block({'type': 'tool_use', 'name': 'Bash', 'input': long})
print('ok')
