#include "util.h"
void	sort_int_tab(int *tab, unsigned int size);
static void	test(int *tab, unsigned int size)
{
	t_tab(tab, size);
	sort_int_tab(tab, size);
	t_s("   -> ");
	t_tab(tab, size);
}
int	main(void)
{
	int	t1[] = {5, 1, 4, 2, 3};
	int	t2[] = {1};
	int	t3[] = {3, 3, 1, 2, 1};
	int	t4[] = {-1, -50, 20, 0};
	int	t5[] = {1, 2, 3, 4};
	int	t6[] = {2147483647, -2147483648, 0};
	int	t7[] = {10, 9, 8, 7, 6, 5, 4, 3, 2, 1};
	int	t8[] = {8, 3};

	test(t1, 5);
	test(t2, 1);
	test(t3, 5);
	test(t4, 4);
	test(t5, 4);
	test(t6, 3);
	test(t7, 10);
	test(t8, 0);
	t_s("(size 0, nao muda) ");
	t_tab(t8, 2);
	return (0);
}
