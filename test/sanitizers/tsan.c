#include <stdio.h>
#include <threads.h>

int global;

int f(void*)
{
	global = 2;
	return 0;
}

int main()
{
	thrd_t t;
	thrd_create(&t, f, NULL);
	global = 3;
	thrd_join(t, NULL);

	printf("Race condition result: %d\n", global);

	return 0;
}