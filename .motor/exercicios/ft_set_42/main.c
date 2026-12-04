#include "util.h"
void	ft_set_42(int *nbr);
int	main(void)
{
	int	n;

	n = 0;
	ft_set_42(&n);
	t_s("n = 0   -> "); t_n(n); t_s("\n");
	n = -7;
	ft_set_42(&n);
	t_s("n = -7  -> "); t_n(n); t_s("\n");
	return (0);
}
