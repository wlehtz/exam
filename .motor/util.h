#ifndef UTIL_H
# define UTIL_H
# include <unistd.h>

static inline void	t_s(char *s)
{
	int	i;

	i = 0;
	while (s[i])
		i++;
	write(1, s, i);
}

static inline void	t_n(long n)
{
	char	b[24];
	int		i;

	i = 0;
	if (n < 0)
	{
		write(1, "-", 1);
		n = -n;
	}
	if (n == 0)
		write(1, "0", 1);
	while (n > 0)
	{
		b[i++] = '0' + n % 10;
		n /= 10;
	}
	while (i > 0)
		write(1, &b[--i], 1);
}

static inline void	t_tab(int *tab, int size)
{
	int	i;

	i = 0;
	t_s("{");
	while (i < size)
	{
		t_n(tab[i]);
		if (i < size - 1)
			t_s(", ");
		i++;
	}
	t_s("}\n");
}
#endif
