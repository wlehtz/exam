#include "util.h"
unsigned char	reverse_bits(unsigned char octet);
int	main(void)
{
	int	v[] = {0, 1, 2, 38, 128, 255, 15, 170};
	int	i;

	i = 0;
	while (i < 8)
	{
		t_n(v[i]); t_s(" -> "); t_n(reverse_bits((unsigned char)v[i]));
		t_s("\n");
		i++;
	}
	return (0);
}
