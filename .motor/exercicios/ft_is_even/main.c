#include "util.h"
void	ft_is_even(int n);
int	main(void)
{
	int	v[] = {0, 1, 2, 7, -3, -4, 2147483647, -2147483648, 10};
	int	i;

	i = 0;
	while (i < 9)
	{
		t_s("ft_is_even("); t_n(v[i]); t_s(") -> ");
		ft_is_even(v[i]);
		t_s("$\n");
		i++;
	}
	return (0);
}
