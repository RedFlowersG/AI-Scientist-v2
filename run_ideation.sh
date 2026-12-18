#!/usr/bin/env bash
# 用 DeepSeek 跑「想法生成」阶段（纯 API，不需要显卡）
# Linux/WSL 用本脚本；Windows 双击 run_ideation.bat。
set -euo pipefail

cd "$(dirname "$0")"

# 读取 .env（若存在）
if [ -f .env ]; then
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
fi

if [ -z "${DEEPSEEK_API_KEY:-}" ]; then
  echo "请先在 .env 里写 DEEPSEEK_API_KEY=sk-xxx ，或 export DEEPSEEK_API_KEY"
  exit 1
fi

if [ -x .venv/bin/python ]; then
  PY=.venv/bin/python
elif [ -x .venv/Scripts/python.exe ]; then
  PY=.venv/Scripts/python.exe
else
  echo "找不到 .venv，请先运行 setup_wsl.sh（Windows 侧用 python -m venv .venv）"
  exit 1
fi

MODEL="${MODEL:-deepseek-v4-flash}"
GEN="${GEN:-1}"
REF="${REF:-3}"

# 复制一份 workshop 输入到 runs/，避免改动仓库里已有的示例 json
mkdir -p runs
cp ai_scientist/ideas/i_cant_believe_its_not_better.md runs/workshop.md

echo "模型=$MODEL  生成数=$GEN  反思数=$REF"
"$PY" ai_scientist/perform_ideation_temp_free.py \
  --workshop-file runs/workshop.md \
  --model "$MODEL" \
  --max-num-generations "$GEN" \
  --num-reflections "$REF"

echo "完成。输出: runs/workshop.json"
