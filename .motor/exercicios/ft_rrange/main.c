#include "util.h"
#include <stdlib.h>
int	*ft_rrange(int start, int end);
static void	test(int a, int b)
{
	int	*r;
	int	n;

	n = (a > b ? a - b : b - a) + 1;
	r = ft_rrange(a, b);
	t_s("("); t_n(a); t_s(", "); t_n(b); t_s(") -> ");
	t_tab(r, n);
	free(r);
}
int	main(void)
{
	test(1, 3);
	test(-1, 2);
	test(0, 0);
	test(0, -3);
	test(5, 1);
	test(-10, -7);
	return (0);
}
