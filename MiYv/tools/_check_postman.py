import json
import re
import yaml

d = yaml.safe_load(open(r'd:\FirstAgent\MiYvTianJian\MiYv\openapi.yaml', encoding='utf-8'))
spec = {}
for p, ops in d['paths'].items():
    for m, op in ops.items():
        if m in ('get', 'post', 'put', 'patch', 'delete'):
            spec[(m.upper(), p)] = op['x-api-id']

coll = json.load(open(r'd:\FirstAgent\MiYvTianJian\MiYv\miyu-api.postman_collection.json', encoding='utf-8'))
reqs = []

def walk(items):
    for it in items:
        if 'item' in it:
            walk(it['item'])
        elif 'request' in it:
            reqs.append(it)

walk(coll.get('item', []))
print('postman requests:', len(reqs))

norm = []
for it in reqs:
    r = it['request']
    method = r['method'].upper()
    raw = r['url']['raw'] if isinstance(r['url'], dict) else str(r['url'])
    raw = re.sub(r'{{[^}]+}}', '', raw)
    path = raw.split('?')[0]
    path = re.sub(r'^https?://[^/]+', '', path)
    if not path.startswith('/api/v1'):
        path = '/api/v1' + (path if path.startswith('/') else '/' + path)
    path = re.sub(r':(\w+)', r'{\1}', path)
    norm.append((method, path, it['name']))

missing, extra = [], []
for (m, p, name) in norm:
    hit = None
    for (sm, sp), aid in spec.items():
        if sm == m and sp == p:
            hit = aid
            break
    if not hit:
        missing.append((m, p, name))
print('\n--- postman 中 openapi 找不到的请求 ---')
for x in missing:
    print(' | '.join(x))

print('\n--- openapi 中 postman 未覆盖的接口 ---')
pm = {(m, p) for (m, p, _) in norm}
for (sm, sp), aid in spec.items():
    if (sm, sp) not in pm:
        print(aid, sm, sp)