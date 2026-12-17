#!/usr/bin/env bash
# detect_watermark.sh —— 扫描未授权复制水印（需设置 WATERMARK_ID 环境变量）
# 用法:
#   WATERMARK_ID=<你的水印ID> ./scripts/detect_watermark.sh [目录]
set -euo pipefail

TOKEN="${WATERMARK_ID:-}"
targets=("$@"); [ ${#targets[@]} -eq 0 ] && targets=(".")

echo "== 1) 显式标记 =="
if [ -z "$TOKEN" ]; then
  echo "   未设置 WATERMARK_ID 环境变量，跳过显式标记检测（仅做零宽水印扫描）。"
  echo "   用法: WATERMARK_ID=<你的水印ID> $0 [目录]"
else
  if grep -rIn -- "$TOKEN" "${targets[@]}" 2>/dev/null | head -20; then
    echo "   >> 找到显式标记"
  else
    echo "   >> 未找到显式标记"
  fi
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
                if fn == '.git':
                    continue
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
echo "提示：若在他人仓库 / 付费产品中发现上述任一标记，说明其未经授权复制了本项目。"
