#include "util.h"
int	ft_max_index(int *tab, int size);
int	main(void)
{
	int	t1[] = {1, 5, 3};
	int	t2[] = {9, 9, 2};
	int	t3[] = {-5, -2, -9};
	int	t4[] = {-2147483648};
	int	t5[] = {1, 2, 3, 4, 10};
	int	t6[] = {3, 1, 7, 7, 0};

	t_s("{1, 5, 3}        -> "); t_n(ft_max_index(t1, 3)); t_s("\n");
	t_s("{9, 9, 2}        -> "); t_n(ft_max_index(t2, 3)); t_s("\n");
	t_s("{-5, -2, -9}     -> "); t_n(ft_max_index(t3, 3)); t_s("\n");
	t_s("{-2147483648}    -> "); t_n(ft_max_index(t4, 1)); t_s("\n");
	t_s("{1, 2, 3, 4, 10} -> "); t_n(ft_max_index(t5, 5)); t_s("\n");
	t_s("{3, 1, 7, 7, 0}  -> "); t_n(ft_max_index(t6, 5)); t_s("\n");
	t_s("size 0           -> "); t_n(ft_max_index(t1, 0)); t_s("\n");
	t_s("size -1          -> "); t_n(ft_max_index(t1, -1)); t_s("\n");
	return (0);
}
