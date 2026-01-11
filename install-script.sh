#!/bin/bash


ELEMENT=$1


# 定义处理器架构
arch=$(uname -m)
case $arch in
    aarch64)
        arch="arm64"
        echo "Your system is running on an ARM 64-bit architecture (aarch64)."
        ;;
    x86_64)
        arch="x64"
        echo "Your system is running on an x86 64-bit architecture (x86_64)."
        ;;
    *)
        echo "Your system is running on an unknown architecture: $arch"
        exit 1
        ;;
esac


# 强制校验必要参数
if [ -z "$ELEMENT" ] || [ -z "$ELEMENT" ]; then
    echo "./install-script.sh 1.95.3:f1a4fb101478ce6ec82fe9627c43efbf9e9"
    exit 1
fi

version=${ELEMENT#*:}
echo "arch is $arch"
echo "param is $ELEMENT"
echo "version is ${version}"

# 下载服务器的 tar.gz 文件
mkdir -p "/root/.vscode-server/cli/servers/Stable-$version/"
cd "/root/.vscode-server/cli/servers/Stable-$version/"
wget -O vscode-server-linux-${arch}.tar.gz https://update.code.visualstudio.com/commit:${version}/server-linux-${arch}/stable
tar -xzf vscode-server-linux-${arch}.tar.gz
mv ./vscode-server-linux-${arch} ./server
chmod +x ./server
rm vscode-server-linux-${arch}.tar.gz

# 下载CLI 的 tar.gz 文件
cd /root/.vscode-server/
wget -O vscode-cli-${version}.tar.gz https://update.code.visualstudio.com/commit:${version}/cli-alpine-${arch}/stable
tar zxvf vscode-cli-${version}.tar.gz
mv ./code ./code-${version}
chmod +x ./code-${version}
rm /root/.vscode-server/vscode-cli-${version}.tar.gz
