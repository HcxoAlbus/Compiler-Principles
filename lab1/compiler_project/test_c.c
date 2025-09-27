#include <stdio.h>

extern void putint(int);
extern void putch(int);
extern int getint();

int main() {
    putint(42);
    putch(10);
    return 0;
}