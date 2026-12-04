#include "util.h"
void	ft_swap_char(char *a, char *b);
static void	show(char a, char b)
{
	t_s("'"); write(1, &a, 1); t_s("' '"); write(1, &b, 1); t_s("'");
}
int	main(void)
{
	char	a[] = {'a', 'X', '4', '!'};
	char	b[] = {'b', 'y', '2', '!'};
	int		i;

	i = 0;
	while (i < 4)
	{
		show(a[i], b[i]);
		ft_swap_char(&a[i], &b[i]);
		t_s(" -> ");
		show(a[i], b[i]);
		t_s("\n");
		i++;
	}
	return (0);
}
