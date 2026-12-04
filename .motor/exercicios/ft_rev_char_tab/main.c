#include "util.h"
void	ft_rev_char_tab(char *tab, int size);
static void	test(char *tab, int size)
{
	write(1, tab, size); t_s(" (size "); t_n(size); t_s(") -> ");
	ft_rev_char_tab(tab, size);
	write(1, tab, size); t_s("$\n");
}
int	main(void)
{
	char	t1[] = {'a', 'b', 'c', 'd', 'e'};
	char	t2[] = {'1', '2', '3', '4', '5', '6'};
	char	t3[] = {'x'};
	char	t4[] = {'a', 'b'};
	char	t5[] = {'h', 'e', 'l', 'l', 'o', 'Z', 'Z'};

	test(t1, 5);
	test(t2, 6);
	test(t3, 1);
	test(t4, 2);
	test(t5, 5);
	test(t1, 0);
	write(1, t5, 7); t_s(" <- o resto do array nao pode mudar\n");
	return (0);
}
