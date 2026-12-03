#include <print>

struct A
{
	virtual ~A() = default;
};
struct B: A
{
	int b = 2;
};

int main()
{
	A* a = new A;
	B* b = static_cast<B*>(a);
	b->b = 42;	

	return 0;
}