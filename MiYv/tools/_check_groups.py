import yaml
from collections import OrderedDict

d = yaml.safe_load(open(r'd:\FirstAgent\MiYvTianJian\MiYv\openapi.yaml', encoding='utf-8'))
groups = OrderedDict()
for p, ops in d['paths'].items():
    for m, op in ops.items():
        if m not in ('get', 'post', 'put', 'patch', 'delete'):
            continue
        t = op['tags'][0]
        groups.setdefault(t, []).append((op['x-api-id'], m.upper(), p, 'anon' if op.get('security') == [] else 'auth'))
print('tags declared:', [t['name'] for t in d['tags']])
print('total', sum(len(v) for v in groups.values()))
for t, items in groups.items():
    ids = [i[0] for i in items]
    print(f'{t}: {len(items)}  {ids[0]}~{ids[-1]}')
    for i in items:
        print('   ', ' | '.join(i))