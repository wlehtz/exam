#include "util.h"
void	print_bits(unsigned char octet);
int	main(void)
{
	int	v[] = {0, 1, 2, 5, 42, 128, 255, 170};
	int	i;

	i = 0;
	while (i < 8)
	{
		t_n(v[i]); t_s(" -> ");
		print_bits((unsigned char)v[i]);
		t_s("$\n");
		i++;
	}
	return (0);
}
