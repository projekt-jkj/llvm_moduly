#include <stdio.h>
#include <pthread.h>

void* thread(void*)
{
	puts("Thread OK.");
	return 0;
}

int main()
{
	pthread_t t;
	int status = pthread_create(&t, NULL, thread, NULL);
	if (status != 0)
	{
		puts("Thread creation failed.");
		return 1;
	}

	status = pthread_join(t, NULL);

	if (status == 0)
	{
		puts("POSIX threads OK.");
		return 0;
	}
	else
	{
		puts("Thread join failed.");
		return 1;
	}
}