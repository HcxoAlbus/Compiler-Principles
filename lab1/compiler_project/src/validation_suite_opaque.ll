; ======================================================================
;        LLVM IR 版本: validation_suite_opaque.ll
;        使用 Opaque Pointers 特性
;        与 SysY 源程序 validation_suite.sy 功能等价
; ======================================================================

; --- [SysY特性: 全局变量与常量] ---
; @a_const 对应 const int a_const = 100;
@a_const = constant i32 100
; @b_global 对应 int b_global = 200;
@b_global = global i32 200

; --- [SysY特性: 运行时库函数声明] ---
; 必须声明所有需要链接的外部函数
declare i32 @getint()
declare void @putint(i32)
declare void @putch(i32)

; --- [SysY特性: 函数定义, 参数, 返回值, 算术运算] ---
; 对应 int compute(int x, int y)
; (此函数不涉及指针，因此内容不变)
define i32 @compute(i32 %x, i32 %y) {
entry:
  %add_res = add nsw i32 %x, %y         ; 对应 x + y
  %mul_res = mul nsw i32 %x, %y         ; 对应 x * y
  %div_res = sdiv i32 %x, %y            ; 对应 x / y
  %mod_res = srem i32 %x, %y            ; 对应 x % y

  %tmp1 = add nsw i32 %add_res, %mul_res
  %tmp2 = add nsw i32 %tmp1, %div_res
  %final_sum = add nsw i32 %tmp2, %mod_res
  ret i32 %final_sum
}

; --- [SysY特性: 递归函数] ---
; 对应 int factorial(int n)
; (此函数不涉及指针，因此内容不变)
define i32 @factorial(i32 %n) {
entry:
  ; 对应 if (n <= 1)
  %cmp = icmp sle i32 %n, 1
  br i1 %cmp, label %if.then, label %if.else

if.then:                                          ; preds = %entry
  ret i32 1

if.else:                                          ; preds = %entry
  ; 对应 return n * factorial(n - 1)
  %sub = sub nsw i32 %n, 1
  %recursive_res = call i32 @factorial(i32 %sub) ; 递归调用
  %mul = mul nsw i32 %n, %recursive_res
  ret i32 %mul
}

; --- [SysY特性: 主函数] ---
define i32 @main() {
entry:
  ; --- 为所有局部变量在栈上分配空间 (返回通用 ptr 类型) ---
  %a = alloca i32
  %b = alloca i32
  %result = alloca i32
  %i = alloca i32
  %sum = alloca i32
  %fact_res = alloca i32
  %arr = alloca [3 x i32] ; 数组分配

  ; --- putint(11111); putch(10); ---
  call void @putint(i32 11111)
  call void @putch(i32 10)

  ; --- a = getint(); b = getint(); (使用 ptr 类型) ---
  %call_a = call i32 @getint()
  store i32 %call_a, ptr %a
  %call_b = call i32 @getint()
  store i32 %call_b, ptr %b

  ; --- 1. 测试函数调用和算术运算 (使用 ptr 类型) ---
  %a_val_1 = load i32, ptr %a
  %b_val_1 = load i32, ptr %b
  %compute_res = call i32 @compute(i32 %a_val_1, i32 %b_val_1)
  store i32 %compute_res, ptr %result
  call void @putint(i32 %compute_res)
  call void @putch(i32 10)

  ; --- 2. 测试if-else和关系运算 (使用 ptr 类型) ---
  %a_val_2 = load i32, ptr %a
  %b_val_2 = load i32, ptr %b
  %cmp_gt = icmp sgt i32 %a_val_2, %b_val_2
  br i1 %cmp_gt, label %if.true, label %if.false

if.true:                                          ; preds = %entry
  call void @putint(i32 1)
  br label %if.end

if.false:                                         ; preds = %entry
  call void @putint(i32 0)
  br label %if.end

if.end:                                           ; preds = %if.true, %if.false

  ; --- 3. 测试while循环 (使用 ptr 类型) ---
  store i32 0, ptr %i
  store i32 0, ptr %sum
  br label %loop.header

loop.header:                                      ; preds = %if.end, %loop.body
  %i_val_loop = load i32, ptr %i
  %a_val_loop = load i32, ptr %a
  %cmp_loop = icmp slt i32 %i_val_loop, %a_val_loop
  br i1 %cmp_loop, label %loop.body, label %loop.exit

loop.body:                                        ; preds = %loop.header
  %sum_val_old = load i32, ptr %sum
  %i_val_old = load i32, ptr %i
  %sum_new = add nsw i32 %sum_val_old, %i_val_old
  store i32 %sum_new, ptr %sum
  %i_new = add nsw i32 %i_val_old, 1
  store i32 %i_new, ptr %i
  br label %loop.header

loop.exit:                                        ; preds = %loop.header
  %sum_final = load i32, ptr %sum
  call void @putint(i32 %sum_final)
  call void @putch(i32 10)

  ; --- 4. 测试递归 (使用 ptr 类型) ---
  %b_val_3 = load i32, ptr %b
  %fact_call_res = call i32 @factorial(i32 %b_val_3)
  store i32 %fact_call_res, ptr %fact_res
  call void @putint(i32 %fact_call_res)
  call void @putch(i32 10)

  ; --- 5. 测试数组 (使用 ptr 类型) ---
  %a_val_4 = load i32, ptr %a
  %arr_ptr_0 = getelementptr inbounds [3 x i32], ptr %arr, i64 0, i64 0
  store i32 %a_val_4, ptr %arr_ptr_0
  %b_val_4 = load i32, ptr %b
  %arr_ptr_1 = getelementptr inbounds [3 x i32], ptr %arr, i64 0, i64 1
  store i32 %b_val_4, ptr %arr_ptr_1
  %result_val = load i32, ptr %result
  %arr_ptr_2 = getelementptr inbounds [3 x i32], ptr %arr, i64 0, i64 2
  store i32 %result_val, ptr %arr_ptr_2
  
  %arr_val_1_loaded = load i32, ptr %arr_ptr_1
  call void @putint(i32 %arr_val_1_loaded)
  call void @putch(i32 10)
  
  ; --- 6. 测试全局变量 (使用 ptr 类型) ---
  %b_global_old = load i32, ptr @b_global
  %b_global_new = add nsw i32 %b_global_old, 100
  store i32 %b_global_new, ptr @b_global
  %b_global_final = load i32, ptr @b_global
  call void @putint(i32 %b_global_final)
  call void @putch(i32 10)

  ; --- 结束 ---
  call void @putint(i32 99999)
  call void @putch(i32 10)

  ret i32 0
}