#include "util.h"
int	is_power_of_2(unsigned int n);
int	main(void)
{
	unsigned int	v[] = {0, 1, 2, 3, 4, 6, 16, 1023, 1024, 2147483648u,
		4294967295u, 3221225472u};
	int				i;

	i = 0;
	while (i < 12)
	{
		t_n(v[i]); t_s(" -> "); t_n(is_power_of_2(v[i])); t_s("\n");
		i++;
	}
	return (0);
}
