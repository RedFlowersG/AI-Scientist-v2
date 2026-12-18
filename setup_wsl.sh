#!/usr/bin/env bash
# AI-Scientist-v2 — WSL (Ubuntu) 一键环境部署
# 用法：cd ~/AI-Scientist-v2 && bash setup_wsl.sh
set -euo pipefail

echo "=========================================="
echo " AI-Scientist-v2 · WSL 环境部署"
echo "=========================================="

# --- 0. 确认确实在 WSL 里 ---
if ! grep -qi microsoft /proc/version 2>/dev/null; then
  echo "警告: 当前不像 WSL 环境。请在 Ubuntu WSL 终端中运行本脚本。"
  exit 1
fi

# --- 1. 系统依赖（Ubuntu 自带 python3，装 venv 支持即可）---
echo "[1/4] 安装系统依赖..."
sudo apt-get update -y
sudo apt-get install -y python3 python3-venv python3-pip git curl ca-certificates

# --- 2. 定位/准备代码目录 ---
REPO="$HOME/AI-Scientist-v2"
if [ ! -d "$REPO/ai_scientist" ]; then
  # 优先用 Windows 侧预置在 /root 的副本（不依赖 GitHub 网络）
  for cand in /root/AI-Scientist-v2 /opt/AI-Scientist-v2; do
    if [ -d "$cand/ai_scientist" ]; then
      echo "[2/4] 从本地预置副本复制: $cand -> $REPO"
      cp -r "$cand" "$REPO" 2>/dev/null || sudo cp -r "$cand" "$REPO"
      break
    fi
  done
fi
if [ ! -d "$REPO/ai_scientist" ]; then
  echo "[2/4] 克隆仓库到 $REPO ..."
  git clone https://github.com/RedFlowersG/AI-Scientist-v2.git "$REPO"
fi
cd "$REPO"
echo "仓库就绪: $REPO"

# --- 3. Python 虚拟环境 ---
echo "[3/4] 创建虚拟环境并安装依赖..."
python3 -m venv .venv
# shellcheck disable=SC1091
source .venv/bin/activate
python -m pip install --upgrade pip
# 只装「想法生成」所需的最小依赖，跳过 torch/wandb/datasets 等重型包
pip install openai anthropic backoff tiktoken requests

# --- 4. 自检 ---
echo "[4/4] 环境自检..."
python -c "import openai, anthropic, backoff, tiktoken, requests; print('依赖导入 OK')"

echo ""
echo "=========================================="
echo " 环境就绪"
echo "=========================================="
echo "下一步（在 $REPO 目录下）:"
echo "  bash test_deepseek.sh   # 先测 API 通不通"
echo "  bash run_ideation.sh    # 再跑想法生成（自动读 .env 里的 key）"
echo ""
echo "说明: 完整训练实验需要 NVIDIA GPU，本机无 N 卡，跑不了；"
echo "      上述两套脚本走的是 DeepSeek API 的想法生成阶段，无需显卡。"
