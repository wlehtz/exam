#include "util.h"
void	ft_putnbr_paren(int nb);
int	main(void)
{
	int	v[] = {0, 42, -42, 7, -1, 2147483647, -2147483648, 1000, -100};
	int	i;

	i = 0;
	while (i < 9)
	{
		ft_putnbr_paren(v[i]);
		t_s("$\n");
		i++;
	}
	return (0);
}
