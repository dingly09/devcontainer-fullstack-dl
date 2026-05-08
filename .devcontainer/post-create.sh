#!/bin/bash
set -e

echo "============================================"
echo "  🚀 DevContainer 初始化中..."
echo "============================================"

# ── 0. 检测网络环境 ─────────────────────────────────
# 尝试访问 Google 判断是否有代理，决定是否使用国内镜像
USE_MIRROR=false
if ! curl -s --connect-timeout 3 https://www.google.com > /dev/null 2>&1; then
    echo "⚠️  检测到无法直连外网，自动切换国内镜像源"
    USE_MIRROR=true
else
    echo "✅ 检测到可直连外网（代理/海外环境），使用官方源"
fi

# ── 1. 安装 OpenCode AI ─────────────────────────────
echo "📦 安装 opencode-ai..."
if [ "$USE_MIRROR" = true ]; then
    sudo npm config -g set registry https://registry.npmmirror.com
fi
sudo npm install -g opencode-ai

# ── 2. 配置 Conda 镜像源 ────────────────────────────
echo "🐍 配置 Conda..."
if [ "$USE_MIRROR" = true ]; then
    conda config --set show_channel_urls yes
    conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/main/
    conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/free/
    conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud/pytorch/
    conda config --remove channels defaults 2>/dev/null || true
    echo "   → 已配置清华镜像源"
else
    echo "   → 使用默认 Conda 官方源"
fi

# ── 3. 配置 pip 镜像源 ──────────────────────────────
echo "📦 配置 pip..."
mkdir -p ~/.pip
if [ "$USE_MIRROR" = true ]; then
    cat > ~/.pip/pip.conf << 'EOF'
[global]
index-url = https://mirrors.aliyun.com/pypi/simple/
trusted-host = mirrors.aliyun.com
EOF
    echo "   → 已配置阿里云镜像源"
else
    echo "   → 使用默认 PyPI 官方源"
fi

# ── 4. 配置 Maven 国内镜像源 ────────────────────────
echo "📦 配置 Maven..."
MAVEN_SETTINGS_DIR="$HOME/.m2"
mkdir -p "$MAVEN_SETTINGS_DIR"
if [ "$USE_MIRROR" = true ]; then
    cat > "$MAVEN_SETTINGS_DIR/settings.xml" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<settings>
  <mirrors>
    <mirror>
      <id>aliyun</id>
      <name>Aliyun Maven Mirror</name>
      <mirrorOf>central</mirrorOf>
      <url>https://maven.aliyun.com/repository/central</url>
    </mirror>
    <mirror>
      <id>aliyun-public</id>
      <name>Aliyun Public Maven Mirror</name>
      <mirrorOf>public</mirrorOf>
      <url>https://maven.aliyun.com/repository/public</url>
    </mirror>
  </mirrors>
</settings>
EOF
    echo "   → 已配置阿里云镜像源"
else
    echo "   → 使用默认 Maven Central 官方源"
fi

echo "🔧 修复目录权限..."
sudo chown -R vscode:vscode /home/vscode

# ── 5. 环境验证 ─────────────────────────────────────
echo ""
echo "============================================"
echo "  ✅ 环境验证"
echo "============================================"
echo "  Java:    $(java -version 2>&1 | head -1)"
echo "  Maven:   $(mvn -version 2>&1 | head -1)"
echo "  Node:    $(node -v)"
echo "  npm:     $(npm -v)"
echo "  Conda:   $(conda -V)"
echo "  Python:  $(python -V)"
echo "  CUDA:    $(nvcc --version 2>/dev/null | grep release || echo 'N/A (需在 GPU 环境中验证)')"
echo "  GPU:     $(nvidia-smi --query-gpu=name --format=csv,noheader 2>/dev/null || echo 'N/A (需在 GPU 环境中验证)')"
echo "  Mirror:  $([ "$USE_MIRROR" = true ] && echo '国内镜像' || echo '官方源')"
echo "============================================"
echo "  🎉 初始化完成！"
echo "============================================"
