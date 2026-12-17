#!/usr/bin/env bash
# 在 WSL 里用 DeepSeek 跑「想法生成」阶段（纯 API，不需要显卡）
set -euo pipefail

if [ -z "${DEEPSEEK_API_KEY:-}" ]; then
  echo "请先设置 key: export DEEPSEEK_API_KEY=\"sk-你的key\""
  exit 1
fi

cd "$(dirname "$0")"
# shellcheck disable=SC1091
source .venv/bin/activate

MODEL="${MODEL:-deepseek-v4-flash}"
GEN="${GEN:-2}"
REF="${REF:-2}"

echo "模型=$MODEL  生成数=$GEN  反思数=$REF"
echo "小参数先试通，确认无误后再调大 GEN/REF。"

python ai_scientist/perform_ideation_temp_free.py \
  --workshop-file "ai_scientist/ideas/i_cant_believe_its_not_better.md" \
  --model "$MODEL" \
  --max-num-generations "$GEN" \
  --num-reflections "$REF"

echo "完成。结果见 ai_scientist/ideas/i_cant_believe_its_not_better.json"
