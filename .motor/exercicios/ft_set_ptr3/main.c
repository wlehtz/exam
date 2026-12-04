#include "util.h"
void	ft_set_ptr3(int ***nbr);
int	main(void)
{
	int	n;
	int	*p;
	int	**pp;

	n = 0;
	p = &n;
	pp = &p;
	ft_set_ptr3(&pp);
	t_s("n = "); t_n(n); t_s("\n");
	return (0);
}
