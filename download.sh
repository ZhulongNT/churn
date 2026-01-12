#!/bin/bash


# 可通过环境变量或参数指定
REPO="${REPO:-microsoft/vscode}"
API_URL="https://api.github.com/repos/${REPO}/releases"
PER_PAGE="${PER_PAGE:-3}"

# 依赖检查，找不到直接报错，建议在 Dockerfile 预装依赖
missing=""
for dep in jq curl wget; do
    if ! command -v "$dep" &> /dev/null; then
        echo "[ERROR] 依赖未安装: $dep，请在 Dockerfile 中先安装。" >&2
        missing=1
    fi
done
if [ -n "$missing" ]; then
    exit 1
fi

# 从 GitHub API 获取发布版本的函数
fetch_tags() {
    echo "正在从 ${REPO} 获取最新的 ${PER_PAGE} 个发布版本/标签..." >&2

    response=$(curl -s -H "Accept: application/vnd.github.v3+json" \
                    "${API_URL}?page=1&per_page=${PER_PAGE}")

    if [ -z "$response" ]; then
        echo "错误：获取发布版本失败" >&2
        exit 1
    fi

    # 检查响应是否为空或包含错误
    if echo "$response" | grep -q "Not Found"; then
        echo "错误：未找到仓库" >&2
        exit 1
    fi

    echo "$response"
}

# 获取标签对应的 commit SHA 的函数
get_commit_sha() {
    local tag_name=$1
    local commit_url="https://api.github.com/repos/${REPO}/git/refs/tags/${tag_name}"

    local response=$(curl -s -H "Accept: application/vnd.github.v3+json" "$commit_url")

    # 从标签引用中提取 commit SHA
    local commit_sha=$(echo "$response" | jq -r '.object.sha // empty')

    # 如果是注释标签，需要获取目标 commit SHA
    local object_type=$(echo "$response" | jq -r '.object.type // empty')

    if [ "$object_type" = "tag" ]; then
        # 对于注释标签，需要获取标签对象来找到 commit SHA
        local tag_object_url=$(echo "$response" | jq -r '.object.url')
        local tag_object=$(curl -s -H "Accept: application/vnd.github.v3+json" "$tag_object_url")
        commit_sha=$(echo "$tag_object" | jq -r '.object.sha // empty')
    fi

    echo "$commit_sha"
}

# 解析和显示标签信息的函数
parse_tags() {
    local json="$1"

    # 检查是否有发布版本
    tag_count=$(echo "$json" | jq '. | length' 2>/dev/null)

    if [ -z "$tag_count" ] || [ "$tag_count" = "0" ] || [ "$tag_count" = "null" ]; then
        echo "未找到标签"
        exit 1
    fi

    echo "找到 ${tag_count} 个最新标签："
    echo ""

    # 使用 jq 解析 JSON - 发布版本已按时间倒序排列
    echo "$json" | jq -r '.[] | .tag_name' | while IFS= read -r tag_name; do
        if [ -n "$tag_name" ]; then
            commit_sha=$(get_commit_sha "$tag_name")
            echo "标签名称: $tag_name"
            echo "Commit ID (sha): $commit_sha"
            echo "---"
            ./install-script.sh "$tag_name:$commit_sha"
        else
            echo "空标签名称"
            exit 1
        fi
    done
}

# 主执行函数
main() {
    # 获取并解析标签
    tags_json=$(fetch_tags)
    parse_tags "$tags_json"
}

main
