#include <stdio.h>

int main()
{
	constexpr size_t SIZE = 4;
	int array[SIZE] = {1, 2, 3, 4};
	
	for (int f = 0; f <= SIZE; f++)
	{
		printf("%d\n", array[f]);
	}

	return 0;
}