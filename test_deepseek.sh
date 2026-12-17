#!/usr/bin/env bash
# 测试 WSL 能否连通 DeepSeek API，以及模型名是否正确
set -uo pipefail

if [ -z "${DEEPSEEK_API_KEY:-}" ]; then
  echo "请先设置 key: export DEEPSEEK_API_KEY=\"sk-你的key\""
  exit 1
fi

# 模型名可从环境覆盖，默认用适配后的 deepseek-v4-flash
MODEL="${MODEL:-deepseek-v4-flash}"
echo "测试模型: $MODEL"

RESP=$(curl -sS --max-time 30 https://api.deepseek.com/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -d "{\"model\":\"$MODEL\",\"messages\":[{\"role\":\"user\",\"content\":\"reply with OK only\"}],\"max_tokens\":10}")

echo "$RESP" | head -c 500
echo ""

if echo "$RESP" | grep -q '"choices"'; then
  echo "连通成功。API key 和模型名都正确。"
else
  echo "连通失败。检查: 1) 虚拟机能否上网 2) key 是否有效 3) 模型名是否用错（可 export MODEL=deepseek-chat 再试）。"
fi
