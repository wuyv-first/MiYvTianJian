import yaml
from collections import Counter

d = yaml.safe_load(open(r'd:\FirstAgent\MiYvTianJian\MiYv\openapi.yaml', encoding='utf-8'))
ids = []
oids = []
anon = []
for p, pathitem in d['paths'].items():
    for m, op in pathitem.items():
        if m not in ('get', 'post', 'put', 'patch', 'delete'):
            continue
        ids.append(op['x-api-id'])
        oids.append(op['operationId'])
        if op.get('security') == []:
            anon.append((op['x-api-id'], m.upper(), p))

print('接口总数:', len(ids))
print('x-api-id 重复:', [k for k, v in Counter(ids).items() if v > 1])
print('operationId 重复:', [k for k, v in Counter(oids).items() if v > 1])
print('编号连续:', ids == ['API-%02d' % i for i in range(1, len(ids) + 1)])
print('\n免鉴权接口 (%d):' % len(anon))
for a in anon:
    print('  ', ' | '.join(a))
print('\ntags 声明数:', len(d['tags']))
print('paths 数:', len(d['paths']))