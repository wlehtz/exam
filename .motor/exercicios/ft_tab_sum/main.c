#include "util.h"
int	ft_tab_sum(int *tab, int size);
int	main(void)
{
	int	t1[] = {1, 2, 3, 4, 5};
	int	t2[] = {-10, 10, -5};
	int	t3[] = {42};

	t_s("{1,2,3,4,5} size 5  -> "); t_n(ft_tab_sum(t1, 5)); t_s("\n");
	t_s("{1,2,3,4,5} size 3  -> "); t_n(ft_tab_sum(t1, 3)); t_s("\n");
	t_s("{-10,10,-5} size 3  -> "); t_n(ft_tab_sum(t2, 3)); t_s("\n");
	t_s("{42} size 1         -> "); t_n(ft_tab_sum(t3, 1)); t_s("\n");
	t_s("size 0              -> "); t_n(ft_tab_sum(t1, 0)); t_s("\n");
	t_s("size -3             -> "); t_n(ft_tab_sum(t1, -3)); t_s("\n");
	return (0);
}
