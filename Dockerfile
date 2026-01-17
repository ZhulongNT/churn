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
    jq \
    chromium \
    texlive-xetex texlive-lang-chinese texlive-fonts-recommended \
    fonts-wqy-zenhei fonts-wqy-microhei \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# 安装 code-server
RUN curl -fsSL https://code-server.dev/install.sh | sh

COPY download.sh install-script.sh .

RUN chmod +x ./download.sh ./install-script.sh \
    && ./download.sh

# 安装 Python 数据科学和机器学习相关库
COPY requirements.txt /tmp/
RUN pip install --no-cache-dir --upgrade pip  \
    && pip install --no-cache-dir -r /tmp/requirements.txt

RUN playwright install chromium
