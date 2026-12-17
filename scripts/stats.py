#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""stats.py —— 从「已投记录.md」生成投递统计。
用法：
    python3 scripts/stats.py [记录文件，默认 已投记录.md]

记录文件应为 Markdown 表格，列顺序：
    | 日期 | 公司 | 岗位 | 薪资 | 结果 |
（表头与分隔行会自动跳过）
"""
import sys, os, re, collections

path = sys.argv[1] if len(sys.argv) > 1 else "已投记录.md"
if not os.path.exists(path):
    print(f"未找到 {path}。请按 SKILL.md 的建议先记录已投岗位（表格：日期|公司|岗位|薪资|结果）。")
    sys.exit(1)

rows = []
for line in open(path, encoding="utf-8"):
    line = line.strip()
    if not line.startswith("|"):
        continue
    cells = [c.strip() for c in line.strip("|").split("|")]
    if len(cells) < 5:
        continue
    if set("".join(cells)) <= set("-: "):        # 分隔线
        continue
    if cells[0] in ("日期", "Date", "date"):      # 表头
        continue
    rows.append(cells[:5])

total = len(rows)
print(f"总投递记录：{total} 条\n")
if total == 0:
    sys.exit(0)

# 按结果
res = collections.Counter(r[4] or "未标注" for r in rows)
print("== 按结果 ==")
for k, v in res.most_common():
    print(f"  {k}: {v}")

# 按日期
byday = collections.Counter(r[0] for r in rows)
print("\n== 按日期 ==")
for k in sorted(byday):
    print(f"  {k}: {byday[k]}")

# 按公司
bycomp = collections.Counter(r[1] for r in rows)
print(f"\n== 公司数：{len(bycomp)} 家；投递最多的前 10 ==")
for k, v in bycomp.most_common(10):
    print(f"  {k}: {v}")

# 薪资上限分布
def smax(s):
    m = re.search(r"(\d+)-(\d+)K", s)
    if m:
        return int(m.group(2))
    m = re.search(r"(\d+)K", s)
    return int(m.group(1)) if m else None

buckets = collections.Counter()
for r in rows:
    v = smax(r[3])
    if v is None:
        buckets["未知"] += 1
    elif v < 15:
        buckets["<15K"] += 1
    elif v < 20:
        buckets["15-20K"] += 1
    elif v < 30:
        buckets["20-30K"] += 1
    else:
        buckets["≥30K"] += 1
print("\n== 薪资上限分布 ==")
for k in ["<15K", "15-20K", "20-30K", "≥30K", "未知"]:
    if buckets.get(k):
        print(f"  {k}: {buckets[k]}")
