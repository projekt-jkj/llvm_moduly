#include <stdio.h>

int main()
{
#ifdef __unix__
	printf("llvm_moduly: Clang over Musl and LLVM runtime works\n");
#else
	printf("llvm_moduly: Clang over MinGW CRT and LLVM runtime works\n");
#endif
	printf("Hello world!\n");
	return 0;
}