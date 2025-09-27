# 最小RISC-V测试程序
.text
.globl main

main:
    # 简单测试：输出42然后退出
    li a0, 42
    call putint
    li a0, 10
    call putch
    li a0, 0
    ret