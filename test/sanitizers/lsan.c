#include <stdio.h>
#include <stdlib.h>

int main()
{
	constexpr size_t SIZE = 2;
	int* array = calloc(SIZE, sizeof(int));
	
	for (int f = 0; f < SIZE; f++)
	{
		printf("%d\n", array[f]);
	}

	return 0;
}