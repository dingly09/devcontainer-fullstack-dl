#!/bin/bash
# 遇到错误即停止执行
set -e

echo "============================================"
echo " 🚀 开始配置开发环境镜像源..."
echo "============================================"

# ── 1. 检测网络环境 ─────────────────────────────────
# 尝试访问 Google 判断是否具备外网直连能力
USE_MIRROR=false
echo "🌐 正在检测网络环境..."
if ! curl -s --connect-timeout 3 https://www.google.com > /dev/null 2>&1; then
    echo "⚠️  检测到无法直连外网，将自动切换至国内镜像源。"
    USE_MIRROR=true
else
    echo "✅ 检测到可直连外网（代理/海外环境），将保留/使用官方源。"
fi

# ── 2. 配置 Conda 镜像源 (清华源) ────────────────────
echo -e "\n🐍 配置 Conda..."
if command -v conda &> /dev/null; then
    if [ "$USE_MIRROR" = true ]; then
        conda config --set show_channel_urls yes
        conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/main/
        conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/free/
        conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud/pytorch/
        conda config --remove channels defaults 2>/dev/null || true
        echo "  → 已配置 Conda 清华镜像源"
    else
        # 恢复默认源
        conda config --remove-key channels 2>/dev/null || true
        conda config --add channels defaults
        echo "  → 已恢复 Conda 官方默认源"
    fi
else
    echo "  → 未检测到 conda，跳过配置。"
fi

# ── 3. 配置 pip 镜像源 (阿里云源) ────────────────────
echo -e "\n📦 配置 pip..."
if command -v pip &> /dev/null || command -v pip3 &> /dev/null || command -v python &> /dev/null; then
    mkdir -p ~/.pip
    if [ "$USE_MIRROR" = true ]; then
        cat > ~/.pip/pip.conf << 'EOF'
[global]
index-url = https://mirrors.aliyun.com/pypi/simple/
trusted-host = mirrors.aliyun.com
EOF
        echo "  → 已配置 pip 阿里云镜像源"
    else
        # 删除国内源配置（如果存在）
        rm -f ~/.pip/pip.conf
        echo "  → 已恢复 pip 官方默认源"
    fi
else
    echo "  → 未检测到 pip/python，跳过配置。"
fi

# ── 4. 配置 Maven 镜像源 (阿里云源) ──────────────────
echo -e "\n☕ 配置 Maven..."
if command -v mvn &> /dev/null || [ -d "$HOME/.m2" ]; then
    MAVEN_SETTINGS_DIR="$HOME/.m2"
    mkdir -p "$MAVEN_SETTINGS_DIR"

    if [ "$USE_MIRROR" = true ]; then
        cat > "$MAVEN_SETTINGS_DIR/settings.xml" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<settings>
  <mirrors>
    <mirror>
      <id>aliyun-central</id>
      <name>Aliyun Maven Central Mirror</name>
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
        echo "  → 已配置 Maven 阿里云镜像源"
    else
        # 如果是直连外网，移除自定义的 settings.xml，使用默认官方源
        rm -f "$MAVEN_SETTINGS_DIR/settings.xml"
        echo "  → 已恢复 Maven 官方默认源"
    fi
else
    echo "  → 未检测到 Maven 环境，跳过配置。"
fi

echo -e "\n============================================"
echo " 🎉 镜像源配置完成！"
echo "============================================"