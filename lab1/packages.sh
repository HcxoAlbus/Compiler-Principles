#!/bin/bash

## =================================================================
## SYSY 编译器包安装脚本
##
## 此脚本改编自 CMU-DB BusTub 项目
## 原始作品版权 (c) 2015-2023 Carnegie Mellon University Database Group
## 修改版权 (c) 2024 SysY Compiler Framework Authors
##
## 原始来源: https://github.com/cmu-db/bustub/blob/master/build_support/packages.sh
## 基于 Apache License, Version 2.0 许可证
##
## 此脚本将安装构建和运行 SysY 编译器框架所需的所有包
## =================================================================

# 全局变量
AUTO_INSTALL=false

# 解析命令行参数
parse_args() {
  while [[ $# -gt 0 ]]; do
    case $1 in
      -y|--yes)
        AUTO_INSTALL=true
        shift
        ;;
      -h|--help)
        show_help
        exit 0
        ;;
      *)
        echo "未知选项: $1"
        show_help
        exit 1
        ;;
    esac
  done
}

show_help() {
  echo "用法: $0 [选项]"
  echo ""
  echo "选项:"
  echo "  -y, --yes       自动安装，无需提示"
  echo "  -h, --help      显示此帮助信息"
  echo ""
  echo "示例:"
  echo "  $0                    # 交互式安装"
  echo "  $0 -y                 # 自动安装，无需提示"
}

main() {
  set -o errexit
  
  # 解析命令行参数
  parse_args "$@"
  
  # 在 Linux 上检查 root 权限
  check_root

  if [ "$AUTO_INSTALL" = true ]; then
      install
      verify_installation
  else
      show_installation_info
      read -p "是否继续? [y/N] : " yn
  
      case $yn in
          Y|y) 
              install
              verify_installation
              ;;
          *) 
              echo "安装已取消。"
              ;;
      esac
  fi

  echo "脚本执行完成。"
}

show_installation_info() {
  echo "SYSY 编译器框架包安装"
  echo "============================================"
  echo "将安装以下软件包："
  echo "  - 构建工具 (cmake, make, git, ninja)"
  echo "  - LLVM/Clang 工具链 (clang, clang-format, clang-tidy)"
  echo "  - 词法/语法分析工具 (flex, bison)"
  echo "  - 调试工具 (gdb, valgrind)"
  echo "  - 文档工具 (doxygen, graphviz)"
  echo "  - QEMU 模拟工具"
  echo ""
  echo "将安装软件包。这可能会破坏您现有的工具链。"
  echo "继续操作即表示您承担所有责任。"
}

install() {
  set -x
  UNAME=$(uname | tr "[:lower:]" "[:upper:]" )

  case $UNAME in
    LINUX)
      version=$(cat /etc/os-release | grep VERSION_ID | cut -d '"' -f 2)
      case $version in
        20.04) install_linux ;;
        22.04) install_linux ;;
        24.04) install_linux ;;
        *) give_up ;;
      esac
      ;;

    *) give_up ;;
  esac
}

give_up() {
  set +x
  echo "不支持的发行版 '$UNAME'"
  echo "请联系我们的支持团队获取更多帮助。"
  echo "请确保包含此消息的内容。"
  echo "平台: $(uname -a)"
  echo
  echo "https://github.com/CentaureaHO/SysyCompilerFramework/issues"
  echo
  exit 1
}

install_linux() {
  # 更新 apt-get
  apt-get -y update
  
  # 安装基本构建工具和开发环境
  apt-get -y install \
      build-essential \
      cmake \
      vim \
      make \
      git \
      wget \
      curl
  
  # 安装 GCC multilib 支持
  apt-get -y install \
      gcc \
      gcc-multilib \
      ninja-build \
      pkg-config
  
  # 安装 LLVM/Clang 工具链
  apt-get -y install \
      llvm \
      clang \
      clang-format \
      clang-tidy
  
  # 安装用于词法/语法分析器生成的 flex 和 bison
  apt-get -y install \
      flex \
      bison
  
  # 安装 QEMU 构建依赖
  apt-get -y install \
      libglib2.0-dev \
      libpixman-1-dev
  
  echo "Linux 软件包安装成功完成！"
}

# 检查脚本是否在 Linux 上以 root 身份运行
check_root() {
  if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    if [[ $EUID -ne 0 ]]; then
      echo "此脚本必须在 Linux 系统上以 root 身份运行。"
      echo "请运行: sudo $0"
      exit 1
    fi
  fi
}

# 验证安装
verify_installation() {
  echo "正在验证安装..."
  
  # 检查基本工具
  for tool in clang++ gcc cmake ninja flex bison git vim qemu-system-x86_64; do
    if command -v $tool &> /dev/null; then
      echo "✓ 找到 $tool"
    else
      echo "✗ 未找到 $tool"
    fi
  done
  
  # 检查特定版本
  if command -v clang++ &> /dev/null; then
    echo "✓ clang++ 版本: $(clang++ --version | head -n1)"
  fi
  
  if command -v gcc &> /dev/null; then
    echo "✓ gcc 版本: $(gcc --version | head -n1)"
  fi
  
  if command -v cmake &> /dev/null; then
    echo "✓ cmake 版本: $(cmake --version | head -n1)"
  fi
}

main "$@"
