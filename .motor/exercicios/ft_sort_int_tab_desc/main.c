#include "util.h"
void	ft_sort_int_tab_desc(int *tab, int size);
static void	test(int *tab, int size)
{
	t_tab(tab, size);
	ft_sort_int_tab_desc(tab, size);
	t_s("   -> ");
	t_tab(tab, size);
}
int	main(void)
{
	int	t1[] = {5, 1, 4, 2, 3};
	int	t2[] = {1};
	int	t3[] = {3, 3, 1, 2};
	int	t4[] = {-1, -50, 20, 0};
	int	t5[] = {9, 7, 5, 3};
	int	t6[] = {-2147483648, 2147483647, 0};
	int	t7[] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
	int	t8[] = {8, 3, 99};

	test(t1, 5);
	test(t2, 1);
	test(t3, 4);
	test(t4, 4);
	test(t5, 4);
	test(t6, 3);
	test(t7, 10);
	test(t8, 0);
	t_s("(size 0, o array nao muda) ");
	t_tab(t8, 3);
	return (0);
}
