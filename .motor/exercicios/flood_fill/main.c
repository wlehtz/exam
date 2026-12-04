#include "util.h"
#include "t_point.h"
#include <stdlib.h>
void	flood_fill(char **tab, t_point size, t_point begin);
static char	**mk(char **src, int h, int w)
{
	char	**t;
	int		i;
	int		j;

	t = malloc(sizeof(char *) * h);
	i = -1;
	while (++i < h)
	{
		t[i] = malloc(w + 1);
		j = -1;
		while (++j <= w)
			t[i][j] = src[i][j];
	}
	return (t);
}
static void	test(char **src, int h, int w, int bx, int by)
{
	char	**t;
	t_point	size;
	t_point	begin;
	int		i;

	t = mk(src, h, w);
	size.x = w;
	size.y = h;
	begin.x = bx;
	begin.y = by;
	flood_fill(t, size, begin);
	t_s("begin = {"); t_n(bx); t_s(", "); t_n(by); t_s("}\n");
	i = -1;
	while (++i < h)
	{
		t_s(t[i]); t_s("\n");
		free(t[i]);
	}
	free(t);
	t_s("\n");
}
int	main(void)
{
	char	*z1[] = {"11111111", "10001001", "10010001", "10110001",
		"11100001"};
	char	*z2[] = {"0000", "0110", "0000"};
	char	*z3[] = {"1"};
	char	*z4[] = {"ab", "ba"};

	test(z1, 5, 8, 7, 4);
	test(z1, 5, 8, 1, 1);
	test(z2, 3, 4, 0, 0);
	test(z2, 3, 4, 2, 1);
	test(z3, 1, 1, 0, 0);
	test(z4, 2, 2, 0, 0);
	return (0);
}
