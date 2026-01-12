#!/bin/bash


ELEMENT=$1


# 定义处理器架构
arch=$(uname -m)
case $arch in
    aarch64)
        arch="arm64";;
    x86_64)
        arch="x64";;
    *)
        echo "Unknown architecture: $arch" >&2
        exit 1;;
esac



# 强制校验必要参数
if [ -z "$ELEMENT" ]; then
    echo "Usage: ./install-script.sh <tag:sha>" >&2
    exit 1
fi


version=${ELEMENT#*:}
INSTALL_DIR="${VSCODE_SERVER_DIR:-$HOME/.vscode-server}"
echo "arch: $arch"
echo "param: $ELEMENT"
echo "version: ${version}"
echo "install dir: $INSTALL_DIR"

# 下载服务器的 tar.gz 文件
mkdir -p "$INSTALL_DIR/cli/servers/Stable-$version/"
cd "$INSTALL_DIR/cli/servers/Stable-$version/"
wget -nv -O vscode-server-linux-${arch}.tar.gz https://update.code.visualstudio.com/commit:${version}/server-linux-${arch}/stable
tar -xzf vscode-server-linux-${arch}.tar.gz
mv ./vscode-server-linux-${arch} ./server
chmod +x ./server
rm -f vscode-server-linux-${arch}.tar.gz

# 下载CLI 的 tar.gz 文件
cd "$INSTALL_DIR/"
wget -nv -O vscode-cli-${version}.tar.gz https://update.code.visualstudio.com/commit:${version}/cli-alpine-${arch}/stable
tar -xzf vscode-cli-${version}.tar.gz
mv ./code ./code-${version}
chmod +x ./code-${version}
rm -f "$INSTALL_DIR/vscode-cli-${version}.tar.gz"
