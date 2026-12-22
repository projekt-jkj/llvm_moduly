#include <stdio.h>
#include <pthread.h>

int global;

void *f(void *)
{
	global = 2;
	return NULL;
}

int main()
{
	pthread_t t;
	pthread_create(&t, NULL, f, NULL);
	global = 3;
	pthread_join(t, NULL);

	printf("Race condition result: %d\n", global);

	return 0;
}