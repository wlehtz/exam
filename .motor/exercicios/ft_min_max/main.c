#include "util.h"
void	ft_min_max(int *a, int *b);
int	main(void)
{
	int	x[] = {3, 7, -5, -2147483648, 10, 0};
	int	y[] = {7, 3, -5, 2147483647, -10, -1};
	int	a;
	int	b;
	int	i;

	i = 0;
	while (i < 6)
	{
		a = x[i];
		b = y[i];
		ft_min_max(&a, &b);
		t_s("a="); t_n(x[i]); t_s(" b="); t_n(y[i]);
		t_s(" -> a="); t_n(a); t_s(" b="); t_n(b); t_s("\n");
		i++;
	}
	return (0);
}
