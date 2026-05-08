FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

# ============================================
# 全栈 & 深度学习 开发容器
# 技术栈: Java 17 / Node 20 / CUDA 12.6 / Conda
# ============================================
# 镜像源策略:
#   - 有全局代理: USE_MIRROR=false（官方源，默认）
#   - 无代理/国内: USE_MIRROR=true（国内镜像）
# ============================================

ARG USE_MIRROR=true

# ── 0. 清理默认源 & 安装基础工具 ───────────────────────
RUN rm -f /etc/apt/sources.list.d/ubuntu.sources /etc/apt/sources.list \
    && . /etc/os-release \
    && CODENAME=$VERSION_CODENAME \
    && if [ "$USE_MIRROR" = "true" ]; then \
        MIRROR="http://mirrors.aliyun.com/ubuntu"; \
    else \
        MIRROR="http://archive.ubuntu.com/ubuntu"; \
    fi \
    && echo "deb ${MIRROR}/ ${CODENAME} main restricted universe multiverse" > /etc/apt/sources.list \
    && echo "deb ${MIRROR}/ ${CODENAME}-updates main restricted universe multiverse" >> /etc/apt/sources.list \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ca-certificates \
        gnupg \
        curl \
        wget \
        xz-utils \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# ── 1. 切换 HTTPS 源（已有 ca-certificates） ──────────
RUN . /etc/os-release && CODENAME=$VERSION_CODENAME \
    && if [ "$USE_MIRROR" = "true" ]; then \
        MIRROR="https://mirrors.aliyun.com/ubuntu"; \
    else \
        MIRROR="http://archive.ubuntu.com/ubuntu"; \
    fi \
    && echo "deb ${MIRROR}/ ${CODENAME} main restricted universe multiverse" > /etc/apt/sources.list \
    && echo "deb ${MIRROR}/ ${CODENAME}-updates main restricted universe multiverse" >> /etc/apt/sources.list \
    && echo "deb ${MIRROR}/ ${CODENAME}-backports main restricted universe multiverse" >> /etc/apt/sources.list \
    && echo "deb ${MIRROR}/ ${CODENAME}-security main restricted universe multiverse" >> /etc/apt/sources.list

# ── 2. Node.js 20 LTS ─────────────────────────────────
# 国内使用 npmmirror 二进制安装，海外使用 nodejs.org 官方
ARG NODE_VERSION=20.18.1
RUN if [ "$USE_MIRROR" = "true" ]; then \
        NODE_URL="https://registry.npmmirror.com/-/binary/node/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz"; \
    else \
        NODE_URL="https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz"; \
    fi \
    && echo "Downloading Node.js from: ${NODE_URL}" \
    && curl -fSL --connect-timeout 30 --retry 3 "$NODE_URL" -o /tmp/node.tar.xz \
    && tar -xJf /tmp/node.tar.xz -C /usr/local --strip-components=1 \
    && rm /tmp/node.tar.xz \
    && node -v && npm -v

RUN if [ "$USE_MIRROR" = "true" ]; then \
        npm config -g set registry https://registry.npmmirror.com; \
    fi \
    && npm install -g @anthropic-ai/claude-code

# ── 3. Java 17 + Maven + 系统依赖 ─────────────────────
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        openjdk-17-jdk \
        maven \
        git \
        ripgrep \
        build-essential \
        libgl1 \
        libglib2.0-0t64 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
ENV PATH=${JAVA_HOME}/bin:${PATH}

# ── 4. CUDA 12.6 + cuDNN ──────────────────────────────
# 国内模式: 阿里云优先；海外模式: NVIDIA 官方优先
# 国内模式下额外将 CUDA apt 源重定向到阿里云
RUN . /etc/os-release \
    && UBUNTU_VER=ubuntu$(echo $VERSION_ID | tr -d .) \
    && if [ "$USE_MIRROR" = "true" ]; then \
        (wget -q --timeout=30 "http://mirrors.aliyun.com/NVIDIA-cuda/${UBUNTU_VER}/x86_64/cuda-keyring_1.1-1_all.deb" \
            || wget -q --timeout=60 "https://developer.download.nvidia.com/compute/cuda/repos/${UBUNTU_VER}/x86_64/cuda-keyring_1.1-1_all.deb"); \
    else \
        wget -q --timeout=60 "https://developer.download.nvidia.com/compute/cuda/repos/${UBUNTU_VER}/x86_64/cuda-keyring_1.1-1_all.deb"; \
    fi \
    && dpkg -i cuda-keyring_1.1-1_all.deb \
    && rm -f cuda-keyring_1.1-1_all.deb \
    && if [ "$USE_MIRROR" = "true" ]; then \
        sed -i "s|https://developer.download.nvidia.com/compute|http://mirrors.aliyun.com/NVIDIA-cuda|g" /etc/apt/sources.list.d/cuda-*.list 2>/dev/null || true; \
    fi \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        cuda-toolkit-12-6 \
        cudnn-cuda-12 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

ENV CUDA_HOME=/usr/local/cuda
ENV PATH=/usr/local/cuda/bin:${PATH}
ENV LD_LIBRARY_PATH=/usr/local/cuda/lib64:${LD_LIBRARY_PATH}

# ── 5. Miniconda ──────────────────────────────────────
# 清华镜像没有 py312 版本，使用 latest（始终可用）
RUN if [ "$USE_MIRROR" = "true" ]; then \
        CONDA_URL="https://mirrors.tuna.tsinghua.edu.cn/anaconda/miniconda/Miniconda3-latest-Linux-x86_64.sh"; \
    else \
        CONDA_URL="https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh"; \
    fi \
    && echo "Downloading Miniconda from: ${CONDA_URL}" \
    && wget -q --timeout=60 "${CONDA_URL}" -O /tmp/miniconda.sh \
    && bash /tmp/miniconda.sh -b -p /opt/conda \
    && rm /tmp/miniconda.sh \
    && /opt/conda/bin/conda init bash \
    && /opt/conda/bin/conda clean -afy

# 为 vscode 用户初始化 conda
RUN su vscode -c "/opt/conda/bin/conda init bash"

ENV PATH=/opt/conda/bin:${PATH}
ENV CONDA_AUTO_UPDATE_CONDA=false

# ── 6. 元数据标签 ─────────────────────────────────────
LABEL maintainer="dingly" \
      description="Fullstack & DeepLearning Dev Container" \
      cuda.version="12.6" \
      node.version="${NODE_VERSION}" \
      java.version="17"
