#include <print>
#include <stdlib.h>

int main()
{
	constexpr size_t SIZE = 4;
	int* memory = new int[SIZE];

	for (int f = 0; f < SIZE; f++)
	{
		std::println("{}", memory[f]);
	}

	free(memory);

	return 0;
}