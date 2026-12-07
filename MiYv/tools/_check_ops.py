import yaml

d = yaml.safe_load(open(r'd:\FirstAgent\MiYvTianJian\MiYv\openapi.yaml', encoding='utf-8'))
KEY = '$ref'
for p, ops in d['paths'].items():
    for m, op in ops.items():
        if m not in ('get', 'post', 'put', 'patch', 'delete'):
            continue
        refs = [x.get(KEY, '').split('/')[-1] if isinstance(x, dict) else x for x in op.get('parameters', [])]
        signed = [r for r in refs if r in ('X-Timestamp', 'X-Nonce', 'X-Sign')]
        idem = 'Idempotency-Key' in refs
        if signed or idem:
            print(op['x-api-id'], m.upper(), p, 'sign' if signed else '-', 'idem' if idem else '-')