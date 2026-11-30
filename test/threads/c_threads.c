#include <stdio.h>
#include <threads.h>

int thread(void*)
{
	puts("Thread OK.");
	return 0;
}

int main()
{
	thrd_t t;
	int status;
	
	status = thrd_create(&t, thread, NULL);
	if (status != thrd_success)
	{
		puts("Thread creation failed.");
		return 1;
	}

	status = thrd_join(t, NULL);
	if (status == thrd_success)
	{
		puts("Standard C threads OK.");
		return 0;
	}
	else
	{
		puts("Thread join failed.");
		return 1;
	}
}