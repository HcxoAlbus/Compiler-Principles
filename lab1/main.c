#include <stdio.h>
#include <math.h>
#define SQUARE(x) ((x)*(x))

const int THE_ANSWER = 42;
int global_var = 7;
inline int add(int a, int b) { return a + b; }

double compute_sum(double *arr, int n) {
    double sum = 0.0;
    for (int i = 0; i < n; ++i) {
        sum += sqrt(fabs(arr[i])) + SQUARE(arr[i]);
    }
    return sum;
}

int main() {
    static double data[100];
    for (int i = 0; i < 100; ++i) data[i] = i;
    double total = compute_sum(data, 100);
    printf("Total: %.2f\n", total);
    int result = add(global_var, (int)total) + THE_ANSWER;
    printf("Result: %d\n", result);
    return 0;
}
