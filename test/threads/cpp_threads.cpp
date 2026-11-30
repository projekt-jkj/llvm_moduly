#include <thread>
#include <print>
#include <system_error>

int main()
{
	try
	{
		std::thread t([]
		{
			std::println("Thread OK");
		});
		t.join();
		std::println("Standard C++ threads OK");
		return 0;
	}
	catch(std::system_error& e)
	{
		std::println("Error: {}", e.what());
		return 1;
	}
}