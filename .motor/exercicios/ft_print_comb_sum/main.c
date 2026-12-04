#include "util.h"
void	ft_print_comb_sum(int n);
int	main(void)
{
	int	v[] = {3, 6, 12, 24, 25, 0, -1, 4, 18};
	int	i;

	i = 0;
	while (i < 9)
	{
		t_s("n="); t_n(v[i]); t_s(": ");
		ft_print_comb_sum(v[i]);
		t_s("$\n");
		i++;
	}
	return (0);
}
