#include <print>
#include <thread>

using namespace std;

int global;

void f()
{
	global = 2;
}

int main()
{
	thread t(f);
	global = 3;
	t.join();

	println("Race condition result: {}", global);
}