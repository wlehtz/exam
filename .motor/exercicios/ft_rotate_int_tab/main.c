#include "util.h"
void	ft_rotate_int_tab(int *tab, int size);
static void	test(int *tab, int size)
{
	t_tab(tab, size);
	ft_rotate_int_tab(tab, size);
	t_s("   -> ");
	t_tab(tab, size);
}
int	main(void)
{
	int	t1[] = {1, 2, 3, 4};
	int	t2[] = {9};
	int	t3[] = {1, 2};
	int	t4[] = {5, 4, 3, 2, 1};
	int	t5[] = {-1, 0, 2147483647};

	test(t1, 4);
	test(t2, 1);
	test(t3, 2);
	test(t4, 5);
	test(t5, 3);
	test(t1, 0);
	return (0);
}
