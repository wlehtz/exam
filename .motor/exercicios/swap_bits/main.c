#include "util.h"
unsigned char	swap_bits(unsigned char octet);
int	main(void)
{
	int	v[] = {0, 1, 65, 255, 240, 15, 170, 38};
	int	i;

	i = 0;
	while (i < 8)
	{
		t_n(v[i]); t_s(" -> "); t_n(swap_bits((unsigned char)v[i]));
		t_s("\n");
		i++;
	}
	return (0);
}
