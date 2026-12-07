import re
import yaml

md = open(r'd:\FirstAgent\MiYvTianJian\MiYv\_spec_full.md', encoding='utf-8').read()
lines = md.split('\n')

resp = {}
cur = None
mode = None
for line in lines:
    m = re.match(r'### API-(\d\d)\s', line)
    if m:
        cur = 'API-' + m.group(1)
        mode = None
        resp.setdefault(cur, [])
        continue
    if line.startswith('## '):
        cur = None
        continue
    if cur and re.match(r'表\d+\s+API-\d+\s+响应字段', line):
        mode = 'resp'
        continue
    if cur and mode and line.startswith('|'):
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        if not cells or set(cells) <= {'---'} or cells[0] in ('字段', '参数'):
            continue
        resp[cur].append(cells[0])
    elif cur and mode and line.startswith('###'):
        mode = None


def data_props(schema):
    if not isinstance(schema, dict):
        return []
    props = schema.get('properties', {})
    if 'data' in props and isinstance(props['data'], dict):
        return list(props['data'].get('properties', {}).keys())
    return []


d = yaml.safe_load(open(r'd:\FirstAgent\MiYvTianJian\MiYv\openapi.yaml', encoding='utf-8'))
ops = {}
for p, pathitem in d['paths'].items():
    for m, op in pathitem.items():
        if m not in ('get', 'post', 'put', 'patch', 'delete'):
            continue
        content = op.get('responses', {}).get('200', {}).get('content', {})
        schema = None
        for ct in ('application/json', 'text/event-stream'):
            if ct in content:
                schema = content[ct].get('schema')
                break
        ops[op['x-api-id']] = {'m': m.upper(), 'p': p, 'props': data_props(schema)}

print('=== 响应字段差异（文档表 vs openapi data 属性） ===')
diff = 0
for aid in sorted(ops):
    doc = set(resp.get(aid, []))
    oas = set(ops[aid]['props'])
    if doc != oas:
        diff += 1
        print(aid, ops[aid]['m'], ops[aid]['p'])
        print('   仅文档:', sorted(doc - oas))
        print('   仅openapi:', sorted(oas - doc))
print('\n差异接口数:', diff, '/', len(ops))