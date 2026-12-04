#include "util.h"
void	ft_putnbr_spaced(int nb);
int	main(void)
{
	int	v[] = {0, 7, 42, -42, -305, 1000, 2147483647, -2147483648, -9};
	int	i;

	i = 0;
	while (i < 9)
	{
		ft_putnbr_spaced(v[i]);
		t_s("$\n");
		i++;
	}
	return (0);
}
