"""Fidelity check: the port must reproduce docs/BENCHMARK.md exactly.

The app publishes 12 authored cases with target ranks 3,1,1,1,1,1,1,1,10,none,1
and totals 9/12 top-1, 10/12 top-3, 11/12 shown at any rank. If the port
disagrees anywhere, the port is wrong and the 10k numbers cannot be trusted.
"""
import pathlib
import re

from engine_port import next_question, ranking

APP = pathlib.Path(__file__).resolve().parents[1]
src = (APP / 'tool' / 'benchmark.dart').read_text()
body = src.split('const cases = <Case>[', 1)[1].split('\n];', 1)[0]
cases = []
for blk in body.split('Case(')[1:]:
    q = re.findall(r"'([^']*)'", blk)
    groups = re.findall(r'\{([^}]*)\}', blk)
    ids = lambda g: set(re.findall(r'E_\d+', g))
    ym = re.search(r'yes:\s*\{([^}]*)\}', blk)
    nm = re.search(r'no:\s*\{([^}]*)\}', blk)
    cases.append({'target': q[1], 'checked': ids(groups[0]) if groups else set(),
                  'yes': ids(ym.group(1)) if ym else set(),
                  'no': ids(nm.group(1)) if nm else set()})

ranks = []
for c in cases:
    ans = {i: 'yes' for i in c['checked']}
    for _ in range(5):
        nxt = next_question(ans)
        if nxt is None or 'yes' not in ans.values():
            break
        ans[nxt] = 'yes' if nxt in c['yes'] else 'no' if nxt in c['no'] else 'unsure'
    order = [m['condition'] for m in ranking(ans)]
    ranks.append(order.index(c['target']) + 1 if c['target'] in order else 0)

expected = [3, 1, 1, 1, 1, 1, 1, 1, 10, 1, 0, 1]
print('ranks:', ranks)
print('expected:', expected)
assert ranks == expected, 'port does not reproduce the published table'
print(f'top-1 {sum(r == 1 for r in ranks)}/12, top-3 {sum(0 < r <= 3 for r in ranks)}/12, '
      f'any {sum(r > 0 for r in ranks)}/12 - matches docs/BENCHMARK.md')
