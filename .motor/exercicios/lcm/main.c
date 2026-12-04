#include "util.h"
unsigned int	lcm(unsigned int a, unsigned int b);
int	main(void)
{
	unsigned int	a[] = {4, 6, 0, 5, 7, 12, 1, 21, 100000};
	unsigned int	b[] = {6, 4, 5, 0, 7, 18, 1, 6, 3};
	int				i;

	i = 0;
	while (i < 9)
	{
		t_s("lcm("); t_n(a[i]); t_s(", "); t_n(b[i]); t_s(") = ");
		t_n(lcm(a[i], b[i])); t_s("\n");
		i++;
	}
	return (0);
}
