#include "util.h"
int	max(int *tab, unsigned int len);
int	main(void)
{
	int	t1[] = {1, 5, 3};
	int	t2[] = {-5, -1, -9};
	int	t3[] = {42};
	int	t4[] = {-2147483648, -2147483648};
	int	t5[] = {3, 9, 2, 9, 2147483647};

	t_s("{1, 5, 3} -> "); t_n(max(t1, 3)); t_s("\n");
	t_s("{-5, -1, -9} -> "); t_n(max(t2, 3)); t_s("\n");
	t_s("{42} -> "); t_n(max(t3, 1)); t_s("\n");
	t_s("{INT_MIN, INT_MIN} -> "); t_n(max(t4, 2)); t_s("\n");
	t_s("{3, 9, 2, 9, INT_MAX} -> "); t_n(max(t5, 5)); t_s("\n");
	t_s("len 0 -> "); t_n(max(t1, 0)); t_s("\n");
	return (0);
}
