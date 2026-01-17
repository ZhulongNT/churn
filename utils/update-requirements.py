#!/usr/bin/env python3
"""
更新 requirements.txt 中的包版本
使用 ~= 操作符（兼容性发布），只更新文件中已经存在的包
保留补丁号：~= A.B.C 表示 >= A.B.C, == A.B.*
"""

import re
import subprocess
import sys
from pathlib import Path


def get_installed_packages():
    """获取当前环境中已安装的包及其版本"""
    result = subprocess.run(
        [sys.executable, "-m", "pip", "list", "--format=freeze"],
        capture_output=True,
        text=True,
        check=True
    )
    
    packages = {}
    for line in result.stdout.strip().split('\n'):
        if line and '==' in line:
            package, version = line.split('==', 1)
            packages[package.lower()] = version
    return packages


def parse_requirements_line(line):
    """解析 requirements.txt 中的一行，返回包名和当前内容"""
    line = line.strip()
    
    # 跳过空行和注释
    if not line or line.startswith('#'):
        return None, line
    
    # 处理带版本说明的行
    patterns = [
        r'^([a-zA-Z0-9_.-]+)\s*(==|~=|<=|>=|<|>|!=)\s*([^#\s]+)',  # 带版本操作符
        r'^([a-zA-Z0-9_.-]+)\s*$',  # 只有包名
        r'^([a-zA-Z0-9_.-]+)\s*#',  # 包名后接注释
        r'^([a-zA-Z0-9_.-]+)\s*@',  # 直接URL引用
        r'^-e\s+.*egg=([a-zA-Z0-9_.-]+)',  # 可编辑安装
    ]
    
    for pattern in patterns:
        match = re.match(pattern, line)
        if match:
            package_name = match.group(1).lower()
            return package_name, line
    
    return None, line


def get_compatible_version(version):
    """
    根据当前版本生成兼容性版本说明符 (~=)
    
    PEP 440 规则：
    1. 如果版本号是 A.B.C（三段）：~= A.B.C 等价于 >= A.B.C, == A.B.*
    2. 如果版本号是 A.B（两段）：~= A.B 等价于 >= A.B, == A.*
    
    这里我们使用三段版本号，保留补丁号：~= A.B.C
    """
    version = str(version).strip()
    
    # 匹配版本号，提取主要部分
    version_match = re.match(r'^(\d+)(?:\.(\d+))?(?:\.(\d+))?', version)
    if not version_match:
        # 无法解析的版本格式，返回原版本
        return version
    
    major = version_match.group(1)
    minor = version_match.group(2)
    patch = version_match.group(3)
    
    # 如果有补丁号，返回完整的三段版本号
    if minor is not None and patch is not None:
        return f"{major}.{minor}.{patch}"
    # 如果有次版本号但没有补丁号，补上.0
    elif minor is not None:
        return f"{major}.{minor}.0"
    # 只有主版本号
    else:
        return f"{major}.0.0"


def should_skip_package(package_name, original_line):
    """判断是否应该跳过某个包（不更新）"""
    # 跳过直接URL引用和可编辑安装
    if '@' in original_line or original_line.startswith('-e'):
        return True
    
    return False


def update_requirements_file(requirements_path):
    """更新 requirements.txt 文件，使用 ~= 操作符"""
    installed_packages = get_installed_packages()
    
    # 读取原文件
    with open(requirements_path, 'r') as f:
        lines = f.readlines()
    
    updated_lines = []
    updated_count = 0
    
    for line in lines:
        package_name, original_line = parse_requirements_line(line)
        
        if not package_name:
            # 保持原样（空行、注释等）
            updated_lines.append(line)
            continue
        
        # 检查是否应该跳过此包
        if should_skip_package(package_name, original_line):
            updated_lines.append(line)
            continue
        
        if package_name in installed_packages:
            # 获取当前安装的版本
            installed_version = installed_packages[package_name]
            
            # 对于 ~=，我们使用完整的三段版本号（保留补丁号）
            compatible_version = get_compatible_version(installed_version)
            
            # 构建新行：包名~=兼容版本 + 原注释
            if '#' in original_line:
                # 保留注释
                package_part, comment = original_line.split('#', 1)
                package_part = package_part.strip()
                # 提取包名（去掉版本说明）
                base_package = re.split(r'[=<>!~@\s]', package_part)[0].strip()
                new_line = f"{base_package}~={compatible_version}  #{comment}"
            else:
                # 无注释，直接替换
                base_package = re.split(r'[=<>!~@\s]', original_line.strip())[0].strip()
                new_line = f"{base_package}~={compatible_version}"
            
            if original_line.strip() != new_line.strip():
                updated_count += 1
                print(f"更新: {original_line.strip()} -> {new_line.strip()}")
            
            updated_lines.append(new_line.rstrip() + ('\n' if line.endswith('\n') else ''))
        else:
            # 包未安装，保持原样
            updated_lines.append(line)
    
    # 写回文件
    with open(requirements_path, 'w') as f:
        f.writelines(updated_lines)
    
    return updated_count


def main():
    # 检查 requirements.txt 是否存在
    requirements_path = Path("requirements.txt")
    
    if not requirements_path.exists():
        print("错误: requirements.txt 文件不存在")
        print("请确保在当前目录运行此脚本")
        sys.exit(1)
    
    print("正在获取已安装的包信息...")
    print("正在更新 requirements.txt（使用 ~= 操作符）...\n")
    
    try:
        updated_count = update_requirements_file(requirements_path)
        
        print(f"\n已更新 {updated_count} 个包")
        print(f"文件已保存: {requirements_path}")
        
        # 显示 ~= 操作符的含义说明
        print("\n说明:")
        print("使用的 ~= 操作符遵循 PEP 440 规则：")
        print("  ~=2.28.1 允许 2.28.* 系列的任何版本（>=2.28.1, <2.29）")
        print("  ~=1.23.5 允许 1.23.* 系列的任何版本（>=1.23.5, <1.24）")
        print("  ~=0.5.0 允许 0.5.* 系列的任何版本（>=0.5.0, <0.6）")
        print("\n这样可以在保持兼容性的同时允许补丁版本更新。")
        
    except Exception as e:
        print(f"错误: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()