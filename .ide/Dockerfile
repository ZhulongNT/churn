# 使用 Python 3.13 Bookworm 作为基础镜像
FROM python:3.13-bookworm

# 设置环境变量，支持中文
ENV LANG=C.UTF-8 \
    LANGUAGE=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    DEBIAN_FRONTEND=noninteractive

# 安装常用工具和 SSH 服务
RUN apt-get update && apt-get install -y \
    git \
    wget \
    unzip \
    openssh-server \
    curl \
    vim \
    htop \
    tmux \
    sudo \
    net-tools \
    iputils-ping \
    procps \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# 安装 code-server
RUN curl -fsSL https://code-server.dev/install.sh | sh

# 安装 VSCode 常用插件
RUN code-server --install-extension cnbcool.cnb-welcome \
    && code-server --install-extension redhat.vscode-yaml \
    && code-server --install-extension dbaeumer.vscode-eslint \
    && code-server --install-extension waderyan.gitblame \
    && code-server --install-extension mhutchie.git-graph \
    && code-server --install-extension donjayamanne.githistory \
    && code-server --install-extension ms-python.python \
    && code-server --install-extension ms-python.vscode-pylance \
    && code-server --install-extension ms-toolsai.jupyter \
    && code-server --install-extension ms-azuretools.vscode-docker
