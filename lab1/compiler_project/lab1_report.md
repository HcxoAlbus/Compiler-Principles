# 编译原理实验一：LLVM IR与RISC-V汇编语言编程实验报告

## 6.1 SysY 子集与示例设计

### 语法要点
本实验设计的SysY子集程序 `validation_suite.sy` 覆盖了编译器需要支持的核心语言特性：

1. **数据类型与变量**：
   - 全局常量：`const int a_const = 100;`
   - 全局变量：`int b_global = 200;`
   - 局部变量和数组：`int arr[3];`

2. **函数定义与调用**：
   - 带参数和返回值的函数：`int compute(int x, int y)`
   - 递归函数：`int factorial(int n)`
   - 主函数：`int main()`

3. **控制流结构**：
   - 条件分支：`if-else`语句
   - 循环结构：`while`循环

4. **运算符**：
   - 算术运算：`+, -, *, /, %`
   - 关系运算：`>, <, <=`

5. **数组操作**：
   - 数组声明、赋值和访问

6. **运行时库函数**：
   - 输入函数：`getint()`
   - 输出函数：`putint()`, `putch()`

### 输入输出约定
- **固定输入**：`a = 10`, `b = 3`
- **预期输出序列**：
  ```
  11111     # 开始标记
  47        # compute(10,3) = 13+30+3+1 = 47
  1         # 10 > 3 为真
  45        # 0+1+2+...+9 = 45
  6         # 3! = 6
  3         # arr[1] = 3
  300       # b_global + a_const = 200+100 = 300
  99999     # 结束标记
  ```

### 测试用例说明
该测试程序通过单次运行验证编译器的核心功能，每个输出值都有明确的数学期望值，便于自动化验证编译正确性。

## 6.2 设计与验证标准

### 等价性判定标准
- **功能等价性**：三种实现（SysY源码、LLVM IR、RISC-V汇编）在相同输入下产生完全相同的输出序列
- **语义一致性**：所有算术运算、控制流转移、内存访问行为保持一致

### 与运行库链接策略
- **SysY运行时库**：使用提供的 `libsysy_*.a` 静态库
- **外部函数声明**：在LLVM IR中声明 `getint`, `putint`, `putch` 等函数
- **调用约定遵循**：RISC-V汇编严格遵循RISC-V调用约定（参数通过a0,a1传递，返回值通过a0返回）

## 6.3 成员A（LLVM IR 实现）

### 设计思路

#### 函数映射策略
- **函数签名映射**：SysY函数直接映射为LLVM函数，参数类型`int`映射为`i32`
- **调用约定**：使用LLVM默认调用约定，参数通过寄存器传递
```llvm
define i32 @compute(i32 %x, i32 %y) {
  ; 函数体实现
}
```

#### 变量映射策略
- **全局变量**：直接映射为LLVM全局符号
```llvm
@a_const = constant i32 100     ; 常量
@b_global = global i32 200      ; 全局变量
```
- **局部变量**：使用`alloca`在栈上分配，配合`load`/`store`操作
```llvm
%a = alloca i32                 ; 分配栈空间
store i32 %call_a, ptr %a       ; 存储值
%a_val = load i32, ptr %a       ; 加载值
```

#### 控制流映射策略
- **条件分支**：使用`icmp`指令进行比较，`br`指令进行条件跳转
- **循环结构**：转换为基本块网络，包含循环头、循环体和循环出口

### 关键片段与注释

#### 算术运算实现
```llvm
; 对应 SysY: int add_res = x + y; int mul_res = x * y;
%add_res = add nsw i32 %x, %y         ; nsw: no signed wrap
%mul_res = mul nsw i32 %x, %y         
%div_res = sdiv i32 %x, %y            ; 有符号除法
%mod_res = srem i32 %x, %y            ; 有符号取模
```

#### 递归函数实现
```llvm
define i32 @factorial(i32 %n) {
entry:
  %cmp = icmp sle i32 %n, 1             ; n <= 1 比较
  br i1 %cmp, label %if.then, label %if.else
  
if.then:
  ret i32 1                             ; 基础情况返回1
  
if.else:
  %sub = sub nsw i32 %n, 1              ; n - 1
  %recursive_res = call i32 @factorial(i32 %sub)  ; 递归调用
  %mul = mul nsw i32 %n, %recursive_res ; n * factorial(n-1)
  ret i32 %mul
}
```

#### 数组操作实现
```llvm
%arr = alloca [3 x i32]                 ; 分配3个int的数组
; 访问 arr[1]
%arr_ptr_1 = getelementptr inbounds [3 x i32], ptr %arr, i64 0, i64 1
store i32 %b_val_4, ptr %arr_ptr_1      ; arr[1] = b
%arr_val_1_loaded = load i32, ptr %arr_ptr_1  ; 读取 arr[1]
```

### 与运行库链接与执行验证

#### 编译流程
```bash
clang -O0 -o validation_executable_opaque src/validation_suite_opaque.ll lib/libsysy_x86.a
```

**遇到的问题**：初始版本使用了LLVM的opaque pointer语法（`ptr`类型），但当前LLVM 14.0版本不支持此特性，编译时出现错误：`ptr type is only supported in -opaque-pointers mode`

**解决方案**：将所有opaque pointer语法改为传统的typed pointer语法（如`i32*`），以确保与当前LLVM版本的兼容性

#### 执行验证结果
```bash
$ echo -e "10\n3" | ./validation_executable_opaque
输入: 10, 3
输出:
11111
47
1  
45
6
3
300
99999
TOTAL: 0H-0M-0S-0us
```

✅ **验证成功！** 输出与预期完全一致，证明LLVM IR实现的功能正确性。

## 6.4 成员B（RISC-V 汇编实现）

### 调用约定/寄存器分配/栈帧布局

#### RISC-V调用约定
- **参数传递**：前8个整数参数通过`a0-a7`寄存器传递
- **返回值**：通过`a0`寄存器返回
- **保存寄存器**：
  - 临时寄存器`t0-t6`：调用者保存
  - 保存寄存器`s0-s11`：被调用者保存
  - 返回地址`ra`：被调用者负责保存

#### 栈帧布局设计
```assembly
main函数栈帧 (48字节，16字节对齐):
    +40: ra (返回地址)
    +36: [padding]
    +24: arr[2] 
    +20: arr[1] 
    +16: arr[0] 
    +12: fact_res
    + 8: result
    + 4: b
    + 0: a
```

#### 寄存器分配策略
- **函数参数**：`a0`, `a1` 用于传递函数参数
- **临时计算**：`t0-t3` 用于中间计算结果
- **循环变量**：在`while`循环中使用`t0`(i), `t1`(sum), `t2`(a)
- **地址计算**：使用`la`指令加载全局变量地址

### 关键片段与注释

#### 函数序言/结语标准模式
```assembly
compute:
    addi sp, sp, -16      # 分配栈空间
    sd   ra, 8(sp)        # 保存返回地址
    
    # 函数体...
    
    ld   ra, 8(sp)        # 恢复返回地址
    addi sp, sp, 16       # 释放栈空间
    ret                   # 返回
```

#### 递归函数实现
```assembly
factorial:
    addi sp, sp, -16
    sd   ra, 8(sp)        # 递归需要保存ra
    sd   s0, 0(sp)        # 保存参数n
    
    mv   s0, a0           # s0 = n (被调用者保存寄存器)
    li   t0, 1
    ble  a0, t0, .L_fact_base_case  # if n <= 1
    
    # 递归调用
    addi a0, s0, -1       # 参数 n-1
    call factorial        # 递归调用
    mul  a0, s0, a0       # n * factorial(n-1)
    j    .L_fact_exit
    
.L_fact_base_case:
    li   a0, 1            # 返回1
```

#### 循环控制流实现
```assembly
    li   t0, 0            # i = 0
    li   t1, 0            # sum = 0  
    lw   t2, 0(sp)        # 加载循环上限a
.L_loop_header:
    blt  t0, t2, .L_loop_body    # if (i < a) goto loop_body
    j    .L_loop_exit
.L_loop_body:
    add  t1, t1, t0       # sum += i
    addi t0, t0, 1        # i++
    j    .L_loop_header   # 跳回循环头
.L_loop_exit:
```

#### 全局变量访问
```assembly
    la   t0, b_global     # 加载b_global地址
    lw   t1, 0(t0)        # 读取b_global值
    la   t2, a_const      # 加载a_const地址  
    lw   t3, 0(t2)        # 读取a_const值
    add  t1, t1, t3       # b_global + a_const
    sw   t1, 0(t0)        # 写回b_global
```

### 链接运行验证

#### 编译流程
```bash
# 汇编代码编译
riscv64-linux-gnu-as -march=rv64gc -o validation_suite_riscv.o asm/validation_suite.s
# 链接生成可执行文件  
riscv64-linux-gnu-gcc -static -nostartfiles -e main -o validation_executable_riscv validation_suite_riscv.o lib/libsysy_riscv.a
```

**遇到的问题**：
1. 使用`riscv64-linux-gnu-ld`直接链接时出现未定义引用错误，缺少标准C库函数如`printf`, `scanf`等
2. 手写汇编代码缺少程序启动和退出的标准处理机制

**解决方案**：
1. 使用`riscv64-linux-gnu-gcc`进行链接，自动包含必要的标准库
2. 通过`-nostartfiles -e main`参数指定程序入口点，避免标准启动代码的依赖问题

#### 文件格式验证
```bash
$ file validation_executable_riscv
validation_executable_riscv: ELF 64-bit LSB executable, UCB RISC-V, RVC, double-float ABI, 
version 1 (SYSV), statically linked
```

#### 执行验证结果（使用QEMU模拟器）
```bash
$ echo -e "10\n3" | qemu-riscv64 ./validation_executable_riscv
输入: 10, 3
输出:
11111
47
1
45
6
3
300
99999
TOTAL: 0H-0M-0S-0us
```

✅ **验证成功！** RISC-V版本输出与LLVM IR版本完全一致，证明功能等价性。

#### 技术说明
- **交叉编译工具链**：使用 `gcc-riscv64-linux-gnu` 
- **运行环境**：通过 `qemu-riscv64` 用户模式模拟器运行
- **链接方式**：静态链接，包含完整的SysY运行时库

**注意**：由于RISC-V程序无法在x86平台直接运行，需要使用QEMU模拟器来执行和验证功能

## 6.5 等价性与差异分析

### 语义一致性验证
两种实现在相同输入`(10, 3)`下产生完全一致的输出序列：
- ✅ 算术运算结果一致：`47 = 13+30+3+1`
- ✅ 条件判断结果一致：`10 > 3 → 1`  
- ✅ 循环计算结果一致：`∑(0→9) = 45`
- ✅ 递归计算结果一致：`3! = 6`
- ✅ 数组访问结果一致：`arr[1] = 3`
- ✅ 全局变量操作一致：`200+100 = 300`

### 边界用例处理
1. **整数除法**：`10/3=3` (截断式除法，两种实现一致)
2. **取模运算**：`10%3=1` (符号遵循被除数，一致)
3. **递归边界**：`factorial(1)=1` (正确处理基础情况)
4. **数组边界**：访问`arr[0]`, `arr[1]`, `arr[2]`均在合法范围内

### 体量对比分析
| 指标 | LLVM IR | RISC-V汇编 |
|------|---------|-------------|
| 源代码行数 | 161行 | 191行 |
| 可执行文件大小 | 17KB (动态链接) | 566KB (静态链接) |
| 指令复杂度 | 高级IR指令 | 底层机器指令 |
| 寄存器使用 | 虚拟寄存器(SSA) | 手动管理物理寄存器 |

**分析**：
- **RISC-V汇编**更加冗长，需要显式管理栈帧和寄存器分配
- **LLVM IR**更加简洁，使用SSA形式和虚拟寄存器，抽象层次更高
- **可执行文件**：RISC-V版本更大是因为静态链接了完整运行时库和标准库

## 6.6 优化与实验（加分点）

### 不同优化级别对比实验

#### LLVM IR优化级别测试
```bash
# 测试不同优化级别的影响
clang -O0 -S -emit-llvm validation_suite.sy -o validation_O0.ll
clang -O1 -S -emit-llvm validation_suite.sy -o validation_O1.ll  
clang -O2 -S -emit-llvm validation_suite.sy -o validation_O2.ll
```

#### 预期优化效果分析

**-O0 (无优化)**：
- 保持原有的`alloca`/`load`/`store`模式
- 每个变量访问都对应内存操作
- 函数调用不进行内联

**-O1 (基础优化)**：
- `mem2reg`优化：将频繁访问的栈变量提升为SSA寄存器
- 基础死代码消除
- 简单的常量传播

**-O2 (标准优化)**：
- 函数内联：可能内联`compute`等小函数
- 循环优化：可能展开小循环
- 更激进的常量传播和公共子表达式消除

#### RISC-V编译优化
```bash
# 从C源码编译RISC-V，测试GCC优化
riscv64-linux-gnu-gcc -O0 -S -o validation_riscv_O0.s validation_suite.c
riscv64-linux-gnu-gcc -O2 -S -o validation_riscv_O2.s validation_suite.c
```

**预期优化效果**：
- **-O0**：直接的栈操作，频繁的内存访问
- **-O2**：更好的寄存器分配，减少栈操作，可能的指令调度优化

### 性能Benchmark设计

#### 简单计时测试
```c
// 添加计时测试
#include <time.h>
clock_t start = clock();
// 执行测试函数多次
for(int i = 0; i < 10000; i++) {
    compute(10, 3);
    factorial(10);
}
clock_t end = clock();
```

#### 预期性能差异
1. **LLVM IR**（经过LLVM后端优化）：
   - 更好的指令调度
   - 寄存器分配优化
   - 可能的向量化优化

2. **手写RISC-V汇编**：
   - 完全手动控制，可能不如编译器优化
   - 但避免了编译器开销
   - 更加可预测的性能特征

### 实验总结

本实验成功实现了SysY语言的核心特性在LLVM IR和RISC-V汇编两种不同抽象层次的等价实现：

#### 主要成果
1. **LLVM IR实现**：使用SSA形式和虚拟寄存器，成功编译运行
2. **RISC-V汇编实现**：手写汇编代码完成所有语言特性，成功编译运行
3. **功能验证**：两种实现输出完全一致，证明了语义等价性

#### 技术挑战与解决
1. **LLVM版本兼容性**：解决了opaque pointer语法兼容性问题
2. **RISC-V链接问题**：通过合适的链接参数解决了标准库依赖问题
3. **交叉编译环境**：成功配置RISC-V工具链和QEMU模拟环境

#### 实验价值
本实验验证了编译器前端到后端的完整工具链，展示了从高级语言到中间表示再到目标汇编的转换过程。两种实现在功能上完全等价，但在实现复杂度、可维护性和性能特征上各有特点，体现了编译器设计中抽象层次选择的权衡考量。

**核心验证数据**：
- 输入：`a=10, b=3`
- 输出序列：`11111 → 47 → 1 → 45 → 6 → 3 → 300 → 99999`
- 等价性：✅ 完全一致