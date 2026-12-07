# -*- coding: utf-8 -*-
"""校验 schema.sql：第1段建表可解析、第2段 DML 的 表.列 引用全部真实存在（支持别名）。

用法： python3 verify_sql.py [schema.sql 路径]
输出： 表数、列总数、列引用数、错误明细；退出码非 0 表示存在错误。
"""
import re
import sys
import sqlglot
from sqlglot import exp


def load(path):
    s = open(path, encoding='utf-8').read()
    head = s.split('为止）\n')[1]
    base, dml = head.split('-- <<< BASELINE END')
    return base, dml


def columns(base):
    tabs = {}
    for st in sqlglot.parse(base, read='mysql'):
        if st is None or st.key != 'create':
            continue
        name = st.this.this.name
        cols = [c.this.name for c in st.find_all(exp.ColumnDef)]
        dup = {c for c in cols if cols.count(c) > 1}
        tabs[name] = {'cols': set(cols), 'dup': dup}
    return tabs


def check(dml, tabs):
    refs, errs = 0, []
    for st in sqlglot.parse(dml, read='mysql'):
        if st is None:
            continue
        alias = {}
        for t in st.find_all(exp.Table):
            alias[t.alias or t.name] = t.name
        # 仅 UPDATE/DELETE 的未限定列可安全归属到语句主体表；
        # INSERT ... SELECT 的未限定列属于来源表，不能按目标表判定。
        target = None
        if isinstance(st, (exp.Update, exp.Delete)):
            target = st.this.name
        if target is None and len(set(alias.values())) == 1:
            target = next(iter(alias.values()))
        for col in st.find_all(exp.Column):
            refs += 1
            if not col.table:
                real = target
                if real is None:
                    continue
            else:
                real = alias.get(col.table)
            if real is None:
                errs.append(f'{st.sql()[:60]}… 未知别名 {col.table}')
            elif real not in tabs:
                errs.append(f'表不存在：{real}.{col.name}')
            elif col.name not in tabs[real]['cols']:
                errs.append(f'列不存在：{real}.{col.name}')
    return refs, errs


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else 'schema.sql'
    base, dml = load(path)
    tabs = columns(base)
    total = sum(len(v['cols']) for v in tabs.values())
    dup = {k: v['dup'] for k, v in tabs.items() if v['dup']}
    refs, errs = check(dml, tabs)
    print(f'表数 {len(tabs)}，列总数 {total}，DML 列引用 {refs}，错误 {len(errs)}')
    if dup:
        print('重复列：', dup)
    for e in errs[:20]:
        print(' -', e)
    sys.exit(1 if (errs or dup) else 0)


if __name__ == '__main__':
    main()
#（注：内容由AI生成）
