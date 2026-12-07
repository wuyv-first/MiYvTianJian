import json

coll = json.load(open(r'd:\FirstAgent\MiYvTianJian\MiYv\miyu-api.postman_collection.json', encoding='utf-8'))
targets = ['创建订单', '发起支付', '申请退款', '发布评价', '领取优惠券', '发送对话消息']
reqs = []

def walk(items):
    for it in items:
        if 'item' in it:
            walk(it['item'])
        elif 'request' in it:
            reqs.append(it)

walk(coll.get('item', []))
for it in reqs:
    if any(t in it['name'] for t in targets):
        r = it['request']
        hdrs = [h['key'] for h in r.get('header', []) if not h.get('disabled')]
        print(it['name'], '|', r['method'], '|', r['url']['raw'].split('?')[0])
        print('   headers:', hdrs)