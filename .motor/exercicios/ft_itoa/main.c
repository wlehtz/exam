#include "util.h"
#include <stdlib.h>
char	*ft_itoa(int nbr);
int	main(void)
{
	int		v[] = {0, 42, -42, 7, -1, 1000, 2147483647, -2147483648, 10};
	char	*s;
	int		i;

	i = 0;
	while (i < 9)
	{
		s = ft_itoa(v[i]);
		t_n(v[i]); t_s(" -> \""); t_s(s); t_s("\"\n");
		free(s);
		i++;
	}
	return (0);
}
