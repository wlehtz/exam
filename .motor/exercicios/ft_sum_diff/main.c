#include "util.h"
void	ft_sum_diff(int a, int b, int *sum, int *diff);
int	main(void)
{
	int	a[] = {5, -2, 0, 100, 7};
	int	b[] = {3, 7, 0, -100, 7};
	int	s;
	int	d;
	int	i;

	i = 0;
	while (i < 5)
	{
		s = -999;
		d = -999;
		ft_sum_diff(a[i], b[i], &s, &d);
		t_s("a="); t_n(a[i]); t_s(" b="); t_n(b[i]);
		t_s(" -> sum="); t_n(s); t_s(" diff="); t_n(d); t_s("\n");
		i++;
	}
	return (0);
}
