# 🚀 Fullstack & DeepLearning DevContainer

一个开箱即用的全栈 + 深度学习开发容器配置，基于 VS Code DevContainer，集成了 Java、Node.js、Python (Conda)、CUDA 等完整技术栈。

## ✨ 特性

- **全栈技术栈**：Java 17 + Maven / Node.js 20 / Python (Miniconda)
- **GPU 深度学习**：CUDA 12.6 + cuDNN，开箱即支持 PyTorch、TensorFlow 等框架
- **AI 编程工具**：预装 [Claude Code](https://docs.anthropic.com/en/docs/claude-code) + [OpenCode](https://github.com/opencode-ai/opencode)。**独家亮点：底层无缝接入 DeepSeek API**，让原生 Claude Code 零配置直接调用 DeepSeek 模型，兼顾极致智能与超低成本。
- **数据库集成**：MySQL 8.4 容器，自动健康检查，数据持久化
- **国内镜像自适应**：一键切换阿里云 / 清华 / npmmirror 等国内镜像源，解决网络问题
- **数据持久化**：Maven 仓库、MySQL 数据等通过 Docker Volume 持久化，重建容器不丢失

## 📋 前置要求

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (推荐 4.0+)
- [VS Code](https://code.visualstudio.com/) + [Dev Containers 扩展](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
- **(可选)** NVIDIA GPU + [NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html)（如需 GPU 加速）

## 🚀 快速开始

### 1. 克隆仓库

```bash
git clone https://github.com/<your-username>/devcontainer-fullstack-dl.git
cd devcontainer-fullstack-dl
```

### 2. 配置环境变量

```bash
# 数据库配置
cp .env.example .env
# 编辑 .env，填入你的数据库密码

# AI 工具配置 (可选)
cp .devcontainer/.claude.env.example .devcontainer/.claude.env
# 编辑 .claude.env，填入你的 API Key
```

### 3. 选择网络模式

编辑 `.devcontainer/docker-compose.yml`：

```yaml
args:
  USE_MIRROR: "false"  # 有代理/海外环境 → false
  USE_MIRROR: "true"   # 无代理/国内环境 → true
```

### 4. 打开容器

在 VS Code 中按 `Ctrl+Shift+P`，选择：

```
Dev Containers: Reopen in Container
```

首次构建需要下载约 8-10 GB 的基础镜像（CUDA 较大），请耐心等待。

## 🤖 独家亮点：Claude Code × DeepSeek 无缝接入

本容器的一大特色是在底层通过环境变量拦截，将原本昂贵的 Anthropic API 接口**无缝平替为 DeepSeek** 的高性价比 API。

在不需要修改任何一行 Claude Code 源码的情况下，容器的 `docker-compose.yml` 已经帮你做好了底层环境劫持：

- **URL 重定向**：`ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic`
- **模型智能映射**：将原生 Opus、Sonnet 等模型调用全自动映射到 `deepseek-v4-pro` 和 `deepseek-v4-flash`。

**🎯 如何体验？**
你只需在 `.devcontainer/.claude.env` 中填入你的 **DeepSeek API Key**（而不是 Anthropic Key）：
```bash
ANTHROPIC_AUTH_TOKEN=sk-你的deepseek密钥
```
进入容器后，直接在终端敲击 `claude`，即可享受丝滑的 AI 终端编程体验，不仅代码生成能力强劲，还能为你省下大笔 API 费用！

## 📁 项目结构

```
.
├── .devcontainer/
│   ├── Dockerfile            # 多阶段构建：Ubuntu + Java + Node + CUDA + Conda
│   ├── devcontainer.json     # VS Code DevContainer 配置
│   ├── docker-compose.yml    # 多服务编排 (app + MySQL)
│   ├── post-create.sh        # 容器创建后自动执行的初始化脚本
│   ├── .claude.env.example   # AI 工具 API Key 模板
│   └── .dockerignore         # Docker 构建上下文排除
├── .env.example              # 数据库等环境变量模板
├── setup_mirrors.sh          # 独立的国内镜像源配置脚本（可单独使用）
└── README.md
```

## 🔧 技术栈详情

| 组件 | 版本 | 用途 |
|------|------|------|
| Ubuntu | 24.04 | 基础系统 |
| Java | OpenJDK 17 | 后端开发 (Spring Boot 等) |
| Maven | 系统包管理 | Java 依赖管理 |
| Node.js | 20.18.1 LTS | 前端开发 (Vue/React 等) |
| CUDA | 12.6 | GPU 计算加速 |
| cuDNN | CUDA 12 对应版本 | 深度学习加速 |
| Miniconda | Latest | Python 环境管理 |
| MySQL | 8.4 | 关系型数据库 |

## 🌏 国内镜像源

项目内置了完整的国内镜像源支持，通过 `USE_MIRROR` 参数一键切换：

| 工具 | 国内镜像 |
|------|----------|
| APT | 阿里云 Ubuntu 镜像 |
| Node.js 二进制 | npmmirror |
| npm 注册表 | npmmirror |
| CUDA apt 源 | 阿里云 NVIDIA 镜像 |
| Miniconda 安装包 | 清华 TUNA |
| Conda channels | 清华 TUNA |
| pip / PyPI | 阿里云 |
| Maven | 阿里云 |

## 💾 数据持久化

以下数据通过 Docker Named Volume 持久化，**重建容器不会丢失**：

- `maven-repo` → Maven 本地仓库 (`~/.m2/repository`)
- `mysql-data` → MySQL 数据文件
- `claude-config` → Claude Code 配置
- `opencode-data` / `opencode-config` → OpenCode 数据和配置

## ⚠️ 注意事项

1. **GPU 支持**：如果没有 NVIDIA GPU，请注释掉 `docker-compose.yml` 中的 `deploy.resources.reservations.devices` 部分
2. **磁盘空间**：完整构建后镜像约 15-20 GB，请确保有足够磁盘空间
3. **首次构建**：CUDA Toolkit 下载较慢（约 5 GB），建议首次构建时保持网络稳定
4. **Conda 环境**：`/opt/conda` 目录未持久化，重建容器后需重新安装 Conda 包。建议使用 `environment.yml` 管理依赖

## 📄 License

[MIT](LICENSE)

## 🤝 贡献

欢迎 Issue 和 Pull Request！如有问题或建议，请在 [Issues](https://github.com/dingly09/devcontainer-fullstack-dl/issues) 中反馈。
