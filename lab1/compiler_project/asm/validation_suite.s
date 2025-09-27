# ======================================================================
#        RISC-V 64位汇编版本: validation_suite.s (RV64GC)
#        与 SysY 源程序 validation_suite.sy 功能等价
# ======================================================================

# --- [SysY特性: 数据段 .data section] ---
# 用于存放已初始化的全局变量和常量
.data
.align 3 # 8字节对齐
a_const:
    .word 100 # const int a_const = 100;
b_global:
    .word 200 # int b_global = 200;

# --- [SysY特性: 只读数据段 .rodata section] ---
# 用于存放字符串常量
.section .rodata
start_marker_str:
    .string "11111" # 实际上我们只需要数值
newline_char:
    .string "\n"    # 实际上我们只需要数值 10
end_marker_str:
    .string "99999"

# --- [SysY特性: 代码段 .text section] ---
.text
.align 2
.globl main # 声明main函数为全局可见

# --- [SysY特性: 函数定义, 参数, 返回值, 算术运算] ---
# int compute(int x, int y)
# RISC-V 调用约定: 参数 x 在 a0, y 在 a1
# 返回值在 a0
compute:
    # 函数序言 (对于简单叶子函数可以省略，但这里写出标准形式)
    addi sp, sp, -16  # 在栈上分配16字节空间
    sd   ra, 8(sp)     # 保存返回地址 ra

    # 算术运算
    add  t0, a0, a1    # t0 = x + y (add_res)
    mul  t1, a0, a1    # t1 = x * y (mul_res)
    div  t2, a0, a1    # t2 = x / y (div_res)
    rem  t3, a0, a1    # t3 = x % y (mod_res)

    add  t0, t0, t1    # 累加
    add  t0, t0, t2
    add  a0, t0, t3    # 最终结果放入 a0 作为返回值

    # 函数结语
    ld   ra, 8(sp)     # 恢复返回地址
    addi sp, sp, 16   # 释放栈空间
    ret                # 返回

# --- [SysY特性: 递归函数] ---
# int factorial(int n)
# 参数 n 在 a0
factorial:
    # 函数序言
    addi sp, sp, -16
    sd   ra, 8(sp)     # 保存返回地址
    sd   s0, 0(sp)     # 保存被调用者保存寄存器 s0 (用来存 n)

    mv   s0, a0        # s0 = n

    # if (n <= 1)
    li   t0, 1
    ble  a0, t0, .L_fact_base_case # Branch if Less or Equal

    # 递归调用部分: return n * factorial(n - 1)
    addi a0, s0, -1      # a0 = n - 1 (为递归调用准备参数)
    call factorial       # 递归调用
    mul  a0, s0, a0      # a0 = n * factorial_result

    j    .L_fact_exit

.L_fact_base_case:
    li   a0, 1           # return 1

.L_fact_exit:
    # 函数结语
    ld   s0, 0(sp)
    ld   ra, 8(sp)
    addi sp, sp, 16
    ret

# --- [SysY特性: 主函数] ---
main:
    # 函数序言: 为局部变量分配栈空间
    # a, b, result, i, sum, fact_res (6个int) + arr[3] (3个int) = 9个int = 36字节
    # 需要16字节对齐，所以分配48字节
    addi sp, sp, -48
    sd   ra, 40(sp)    # 保存返回地址

    # --- 准备工作 ---
    li   a0, 11111
    call putint
    li   a0, 10        # ASCII for '\n'
    call putch

    # --- a = getint(); b = getint(); ---
    call getint
    sw   a0, 0(sp)     # 将返回值 (a) 存入栈中偏移为0的位置
    call getint
    sw   a0, 4(sp)     # 将返回值 (b) 存入栈中偏移为4的位置

    # --- 1. 测试函数调用和算术运算 ---
    lw   a0, 0(sp)     # 加载 a 到 a0
    lw   a1, 4(sp)     # 加载 b 到 a1
    call compute
    sw   a0, 8(sp)     # 保存 compute 的结果到 result (偏移8)
    call putint        # a0 中已经是返回值，直接打印
    li   a0, 10
    call putch

    # --- 2. 测试if-else和关系运算 ---
    lw   a0, 0(sp)     # 加载 a
    lw   a1, 4(sp)     # 加载 b
    bgt  a0, a1, .L_if_true # Branch if Greater Than
.L_if_false:
    li   a0, 0
    call putint
    j    .L_if_end
.L_if_true:
    li   a0, 1
    call putint
.L_if_end:
    li   a0, 10
    call putch

    # --- 3. 测试while循环 ---
    li   t0, 0         # i = 0 (使用 t0 作为 i)
    li   t1, 0         # sum = 0 (使用 t1 作为 sum)
    lw   t2, 0(sp)     # 加载 a (循环上限) 到 t2
.L_loop_header:
    blt  t0, t2, .L_loop_body # if (i < a) goto loop_body
    j    .L_loop_exit
.L_loop_body:
    add  t1, t1, t0    # sum = sum + i
    addi t0, t0, 1      # i = i + 1
    j    .L_loop_header
.L_loop_exit:
    mv   a0, t1        # 将 sum 放入 a0 准备打印
    call putint
    li   a0, 10
    call putch

    # --- 4. 测试递归 ---
    lw   a0, 4(sp)     # 加载 b 到 a0
    call factorial
    sw   a0, 12(sp)    # 保存 factorial 结果到 fact_res (偏移12)
    call putint
    li   a0, 10
    call putch

    # --- 5. 测试数组 ---
    # arr 在栈上的地址是 sp+16
    lw   t0, 0(sp)     # 加载 a
    sw   t0, 16(sp)    # arr[0] = a
    lw   t0, 4(sp)     # 加载 b
    sw   t0, 20(sp)    # arr[1] = b
    lw   t0, 8(sp)     # 加载 result
    sw   t0, 24(sp)    # arr[2] = result
    
    lw   a0, 20(sp)    # 加载 arr[1] 的值用于打印
    call putint
    li   a0, 10
    call putch

    # --- 6. 测试全局变量 ---
    la   t0, b_global  # 加载 b_global 的地址
    lw   t1, 0(t0)     # 加载 b_global 的值
    la   t2, a_const   # 加载 a_const 的地址
    lw   t3, 0(t2)     # 加载 a_const 的值
    add  t1, t1, t3    # b_global = b_global + a_const
    sw   t1, 0(t0)     # 写回 b_global
    mv   a0, t1        # 准备打印
    call putint
    li   a0, 10
    call putch

    # --- 结束 ---
    li   a0, 99999
    call putint
    li   a0, 10
    call putch

    # 函数结语
    li   a0, 0         # main 返回 0
    ld   ra, 40(sp)
    addi sp, sp, 48
    ret