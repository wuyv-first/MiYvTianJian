import json

p = r'd:\FirstAgent\MiYvTianJian\MiYv\miyu-api.postman_collection.json'
coll = json.load(open(p, encoding='utf-8'))
changed = []


def walk(items):
    for it in items:
        if 'item' in it:
            walk(it['item'])
            continue
        if 'request' not in it:
            continue
        name = it['name']
        req = it['request']
        path = req['url']['raw'].split('?')[0].replace('{{baseUrl}}', '')
        if path == '/api/v1/payments' and req['method'] == 'POST':
            hdrs = req.setdefault('header', [])
            keys = [h['key'] for h in hdrs]
            if 'Idempotency-Key' not in keys:
                hdrs.append({'key': 'Idempotency-Key', 'value': '{{$guid}}'})
                changed.append(name)


walk(coll.get('item', []))
json.dump(coll, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
print('updated:', changed)