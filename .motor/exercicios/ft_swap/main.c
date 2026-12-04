#include "util.h"
void	ft_swap(int *a, int *b);
int	main(void)
{
	int	x[] = {1, -42, 0, 2147483647, 7};
	int	y[] = {2, 42, 0, -2147483648, 7};
	int	i;

	i = 0;
	while (i < 5)
	{
		t_s("a="); t_n(x[i]); t_s(" b="); t_n(y[i]);
		ft_swap(&x[i], &y[i]);
		t_s(" -> a="); t_n(x[i]); t_s(" b="); t_n(y[i]); t_s("\n");
		i++;
	}
	return (0);
}
