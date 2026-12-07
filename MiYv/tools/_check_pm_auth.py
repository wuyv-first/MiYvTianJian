import json
import re

coll = json.load(open(r'd:\FirstAgent\MiYvTianJian\MiYv\miyu-api.postman_collection.json', encoding='utf-8'))
reqs = []


def walk(items):
    for it in items:
        if 'item' in it:
            walk(it['item'])
        elif 'request' in it:
            reqs.append(it)


walk(coll.get('item', []))
print('name | method | path | headers')
for it in reqs:
    r = it['request']
    path = r['url']['raw'].split('?')[0].replace('{{baseUrl}}', '')
    hdrs = [h['key'] for h in r.get('header', []) if not h.get('disabled')]
    if path in ('/api/v1/comments', '/api/v1/home', '/api/v1/products', '/api/v1/categories'):
        print(it['name'], '|', r['method'], '|', path, '|', hdrs)