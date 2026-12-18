# AI-Scientist-v2 · WSL (Ubuntu) 快速开始

> 背景：这台 Windows 机器上 **WSL Ubuntu 已装好**，代码与 `.env`（含 DeepSeek key）
> 已经预置在 Ubuntu 的 `/root/AI-Scientist-v2`。
> 因为自动化通道被系统安全规则拦截（`wsl.exe` 无法调用），最后几步需要你在
> Ubuntu 终端里亲手执行。整个流程 5 条命令，2 分钟内完成。

## 0. 第一次打开 Ubuntu

开始菜单搜 **Ubuntu** 打开。第一次会让你**创建 Linux 用户名和密码**
（输密码时屏幕不显示，照输回车即可）。

## 1. 在 Ubuntu 终端里依次执行

```bash
# ① 把预置仓库复制到你的家目录（会要你输一次 Linux 密码）
sudo cp -r /root/AI-Scientist-v2 ~/AI-Scientist-v2
sudo chown -R $USER:$USER ~/AI-Scientist-v2

# ② 进入目录
cd ~/AI-Scientist-v2

# ③ 一键装环境：apt 装 python3-venv → 建 .venv → 装依赖
bash setup_wsl.sh

# ④ 测 DeepSeek API（key 已在 .env 里，自动读取）
bash test_deepseek.sh

# ⑤ 跑想法生成（默认 生成 1 个想法、3 轮反思）
bash run_ideation.sh

# 想多生成一些：
# GEN=3 REF=3 bash run_ideation.sh
```

结果输出：`~/AI-Scientist-v2/runs/workshop.json`（每个想法含 Name / Title /
Short Hypothesis / Related Work / Abstract / Experiments / Risk Factors and Limitations）。

## 2. 如果你本来就是 root

直接：

```bash
cd /root/AI-Scientist-v2
bash setup_wsl.sh
bash run_ideation.sh
```

## 说明

- 只能跑「想法生成」阶段（纯 DeepSeek API，无需显卡）。
  **完整训练实验需要 NVIDIA GPU**，这台机器只有 Intel Arc，跑不了。
- Semantic Scholar 免费接口经常 429 限流，脚本已加重试上限（4 次），
  失败会自动降级让模型直接出想法，不影响你拿到 JSON。
- `.env` 已被 `.gitignore` 忽略，不会 push 到 GitHub。
