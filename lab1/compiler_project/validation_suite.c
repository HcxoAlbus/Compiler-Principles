// C语言版本的validation_suite，用于RISC-V测试
extern void putint(int);
extern void putch(int);
extern int getint();

// 全局变量
const int a_const = 100;
int b_global = 200;

// 计算函数
int compute(int x, int y) {
    int add_res = x + y;
    int mul_res = x * y;
    int div_res = x / y;
    int mod_res = x % y;
    return add_res + mul_res + div_res + mod_res;
}

// 递归函数
int factorial(int n) {
    if (n <= 1) {
        return 1;
    }
    return n * factorial(n - 1);
}

int main() {
    // 开始标记
    putint(11111);
    putch(10);
    
    int a, b;
    a = getint();
    b = getint();
    
    // 1. 测试函数调用和算术运算
    int result = compute(a, b);
    putint(result);
    putch(10);
    
    // 2. 测试if-else和关系运算
    if (a > b) {
        putint(1);
    } else {
        putint(0);
    }
    putch(10);
    
    // 3. 测试while循环
    int i = 0;
    int sum = 0;
    while (i < a) {
        sum = sum + i;
        i = i + 1;
    }
    putint(sum);
    putch(10);
    
    // 4. 测试递归
    int fact_res = factorial(b);
    putint(fact_res);
    putch(10);

    // 5. 测试数组
    int arr[3];
    arr[0] = a;
    arr[1] = b;
    arr[2] = result;
    putint(arr[1]);
    putch(10);
    
    // 6. 测试全局变量
    b_global = b_global + a_const;
    putint(b_global);
    putch(10);

    // 结束标记
    putint(99999);
    putch(10);
    
    return 0;
}