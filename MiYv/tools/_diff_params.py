import re
import yaml

md = open(r'd:\FirstAgent\MiYvTianJian\MiYv\_spec_full.md', encoding='utf-8').read()
lines = md.split('\n')

spec_req = {}
spec_resp = {}
cur = None
mode = None
for line in lines:
    m = re.match(r'### API-(\d\d)\s', line)
    if m:
        cur = 'API-' + m.group(1)
        mode = None
        spec_req.setdefault(cur, [])
        spec_resp.setdefault(cur, [])
        continue
    if line.startswith('## '):
        cur = None
        continue
    if cur and re.match(r'表\d+\s+API-\d+\s+请求参数', line):
        mode = 'req'
        continue
    if cur and re.match(r'表\d+\s+API-\d+\s+响应字段', line):
        mode = 'resp'
        continue
    if cur and mode and line.startswith('|'):
        cells = [c.strip() for c in line.strip().strip('|').split('|')]
        if not cells or set(cells) <= {'---'} or cells[0] in ('参数', '字段'):
            continue
        name = cells[0]
        if mode == 'req':
            spec_req[cur].append(name)
        else:
            spec_resp[cur].append(name)
    elif cur and mode and line.startswith('###'):
        mode = None

d = yaml.safe_load(open(r'd:\FirstAgent\MiYvTianJian\MiYv\openapi.yaml', encoding='utf-8'))
REF = '$ref'
ops = {}
params_comp = d['components']['parameters']
for p, pathitem in d['paths'].items():
    for m, op in pathitem.items():
        if m not in ('get', 'post', 'put', 'patch', 'delete'):
            continue
        aid = op['x-api-id']
        names = []
        for prm in op.get('parameters', []):
            if isinstance(prm, dict) and REF in prm:
                names.append(params_comp[prm[REF].split('/')[-1]]['name'])
            elif isinstance(prm, dict):
                names.append(prm.get('name'))
        rb = op.get('requestBody')
        body_props = []
        if rb:
            schema = rb['content'].get('application/json', {}).get('schema', {})
            body_props = list(schema.get('properties', {}).keys())
        ops[aid] = {'method': m.upper(), 'path': p, 'params': names, 'body': body_props}

COMMON = {'Idempotency-Key', 'X-Timestamp', 'X-Nonce', 'X-Sign', 'Authorization'}
print('=== 请求参数差异（文档 vs openapi） ===')
for aid in sorted(ops):
    doc = set(spec_req.get(aid, []))
    oas = set(ops[aid]['params']) | set(ops[aid]['body'])
    doc_norm = doc - COMMON
    oas_norm = oas - COMMON
    if doc_norm != oas_norm:
        print(aid, ops[aid]['method'], ops[aid]['path'])
        print('   仅文档有:', sorted(doc_norm - oas_norm))
        print('   仅openapi有:', sorted(oas_norm - doc_norm))
    hdr_doc = doc & COMMON
    hdr_oas = oas & COMMON
    if hdr_doc != hdr_oas:
        print(aid, '头部差异 文档:', sorted(hdr_doc), ' openapi:', sorted(hdr_oas))