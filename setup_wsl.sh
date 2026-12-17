#!/usr/bin/env bash
# AI-Scientist-v2 — WSL (Ubuntu) 一键环境部署
# 用法：bash setup_wsl.sh
set -euo pipefail

echo "=========================================="
echo " AI-Scientist-v2 · WSL 环境部署"
echo "=========================================="

# --- 0. 确认确实在 WSL 里 ---
if ! grep -qi microsoft /proc/version 2>/dev/null; then
  echo "警告: 当前不像 WSL 环境。请在 Ubuntu WSL 终端中运行本脚本。"
  exit 1
fi

# --- 1. 系统依赖（会要求输入你的 Linux 密码）---
echo "[1/4] 安装系统依赖..."
sudo apt update -y
sudo apt install -y python3.11 python3.11-venv python3-pip git curl ca-certificates

# --- 2. 代码放到 WSL 原生文件系统 ---
# 注意: 不要直接用 /mnt/d/... 下的仓库跑。那是 Windows 文件系统挂载,
#       venv 和 pip 在它上面会出权限/符号链接/性能问题。
REPO="$HOME/AI-Scientist-v2"
if [ -d "$REPO/.git" ]; then
  echo "[2/4] 仓库已存在于 $REPO，拉取更新..."
  git -C "$REPO" pull --ff-only origin main
else
  echo "[2/4] 克隆仓库到 $REPO ..."
  git clone https://github.com/RedFlowersG/AI-Scientist-v2.git "$REPO"
fi
cd "$REPO"

# --- 3. Python 虚拟环境 ---
echo "[3/4] 创建虚拟环境并安装依赖..."
python3.11 -m venv .venv
# shellcheck disable=SC1091
source .venv/bin/activate
python -m pip install --upgrade pip
# 只装「想法生成」所需的最小依赖，跳过 torch/wandb/datasets 等重型包
pip install openai anthropic backoff tiktoken omegaconf matplotlib numpy

# --- 4. 连通性自检 ---
echo "[4/4] 环境自检..."
python -c "import openai, tiktoken, omegaconf; print('依赖导入 OK')"

echo ""
echo "=========================================="
echo " 环境就绪"
echo "=========================================="
echo "下一步（在 $REPO 目录下）:"
echo "  export DEEPSEEK_API_KEY=\"sk-你的key\""
echo "  bash test_deepseek.sh        # 先测 API 通不通"
echo "  bash run_ideation.sh         # 再跑想法生成"
echo ""
echo "说明: 完整训练实验需要 NVIDIA GPU，本机无 N 卡，跑不了；"
echo "      上述两套脚本走的是 DeepSeek API 的想法生成阶段，无需显卡。"
