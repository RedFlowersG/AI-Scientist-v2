# AI-Scientist-v2 在 Ubuntu 虚拟机上运行（DeepSeek API + 纯 CPU）

适用环境：Ubuntu 虚拟机、纯 CPU（无 NVIDIA GPU）、只有 DeepSeek API key。

## 能力边界（先读）

- 本方案只跑通 **「想法生成」(ideation)** 阶段：输入一个研究主题，让 AI 自动生成一批结构化的研究想法并存成 JSON。这一步纯调 API，**不需要 GPU**。
- **完整实验 + 写论文阶段跑不了**：那部分是 `launch_scientist_bfts.py`，会在本地训练神经网络（PyTorch），纯 CPU 极慢且会 OOM，而且它默认调用 Claude / GPT，需另外改 3 处模型配置和 backend base_url。等你租到 GPU 再搞。

## 0. 前置：DeepSeek key 与模型名

DeepSeek 官方模型名已于 2026-07-24 更新：
- `deepseek-v4-flash` —— 非思考模式，便宜快（推荐）
- `deepseek-v4-pro` —— 思考模式，慢但强

base_url 始终是 `https://api.deepseek.com`，OpenAI 兼容格式。本仓库的 `llm.py` 已改好，直接支持这两个名字（以及旧别名 `deepseek-chat`/`deepseek-reasoner` 自动映射）。

## 1. 虚拟机网络自查

```bash
# 测试 DeepSeek API 连通性（把 key 换成你自己的）
export DEEPSEEK_API_KEY="sk-你的key"
curl -s https://api.deepseek.com/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -d '{"model":"deepseek-v4-flash","messages":[{"role":"user","content":"hi"}],"stream":false}' \
  | head -c 300; echo
```
看到一段含 `"choices"` 的 JSON 即为网络 OK。若超时或被拒，说明虚拟机网络受限，先解决联网（NAT/桥接、代理）。

## 2. 安装依赖

```bash
sudo apt update && sudo apt install -y python3.11 python3.11-venv python3-pip git
cd ~
git clone https://github.com/RedFlowersG/AI-Scientist-v2.git
cd AI-Scientist-v2
python3.11 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install openai anthropic backoff tiktoken omegaconf pyyaml
```

说明：想法生成脚本实际只用到 `openai`、`backoff`、`tiktoken`（token 统计）、`anthropic`（llm.py 顶部 import）、`omegaconf`。不需要 PyTorch/CUDA，所以不用装 requirements.txt 全量（那个很大）。

## 3. 配置 key 并运行

```bash
export DEEPSEEK_API_KEY="sk-你的key"

python ai_scientist/perform_ideation_temp_free.py \
  --workshop-file "ai_scientist/ideas/i_cant_believe_its_not_better.md" \
  --model deepseek-v4-flash \
  --max-num-generations 2 \
  --num-reflections 2
```

- `--max-num-generations`：生成几个想法，先设 2 试水。
- `--num-reflections`：每个想法迭代几轮，先设 2。
- 跑通后再逐步调大。

## 4. 结果

输出会写到 `ai_scientist/ideas/i_cant_believe_its_not_better.json`，里面是生成的想法列表（标题、假设、实验方案等）。

## 常见问题

- **`choices=AVAILABLE_LLMS` 报错说模型不在列表**：确认你 pull 的是含本次 commit（`feat: support DeepSeek V4`）的版本；`llm.py` 的 `AVAILABLE_LLMS` 已加入 `deepseek-v4-flash`。
- **网络超时**：先做第 1 步自查；Semantic Scholar 文献检索也可能因网络失败，若报 S2 相关错误，可设 `export S2_API_KEY=` 留空或检查代理。
- **想换更强的推理**：把 `--model` 改成 `deepseek-v4-pro`。
- **Token 成本统计显示为 0**：`token_tracker.py` 的价目表没有 DeepSeek，只影响费用显示，不影响运行。
