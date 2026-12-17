#!/usr/bin/env bash
# detect_canary.sh —— 检测本项目金丝雀标记，用于发现 / 取证未授权复制
# 用法:
#   ./scripts/detect_canary.sh            # 扫描当前目录
#   ./scripts/detect_canary.sh <目录>     # 扫描指定目录/文件
set -euo pipefail

TOKEN="CANARY-JOBAPPLY-b82a4552066b-BOSS-20261217"
targets=("$@"); [ ${#targets[@]} -eq 0 ] && targets=(".")

echo "== 1) 显式金丝雀标记 =="
echo "   token: $TOKEN"
if grep -rIn -- "$TOKEN" "${targets[@]}" 2>/dev/null | head -20; then
  echo "   >> 找到显式标记（本项目自身应包含，正常）"
else
  echo "   >> 未找到显式标记"
fi

echo
echo "== 2) 零宽隐形水印 (U+200B / U+200C) =="
python3 - "${targets[@]}" <<'PY'
import sys, os
found = False
paths = []
for t in sys.argv[1:]:
    if os.path.isfile(t):
        paths.append(t)
    elif os.path.isdir(t):
        for root, _, files in os.walk(t):
            for fn in files:
                if fn in ('.git',): continue
                paths.append(os.path.join(root, fn))
for p in paths:
    try:
        data = open(p, 'rb').read().decode('utf-8', 'ignore')
    except Exception:
        continue
    n = data.count('\u200b') + data.count('\u200c')
    if n > 20:
        print(f"   >> {p}: 发现 {n} 个零宽字符（疑似水印）")
        found = True
if not found:
    print("   >> 未发现明显零宽水印")
PY

echo
echo "提示：若在他人仓库 / 付费产品中发现上述任一标记，"
echo "      说明其未经授权复制了本项目，请到本仓库提 issue 并附链接。"
