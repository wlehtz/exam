#include "util.h"
char	*ft_strcpy(char *s1, char *s2);
static void	test(char *src)
{
	char	dst[64];
	char	*r;
	int		i;

	i = 0;
	while (i < 64)
		dst[i++] = 'X';
	r = ft_strcpy(dst, src);
	t_s("src=\""); t_s(src); t_s("\" dst=\""); t_s(dst);
	t_s("\" retorno==s1: "); t_n(r == dst);
	t_s("\n");
}
int	main(void)
{
	char	d[10];

	test("Hello");
	test("");
	test("Hello Mundo 7");
	test("a b c");
	d[0] = 'Z'; d[1] = 'Z'; d[2] = 'Z'; d[3] = 'Z'; d[4] = 0;
	ft_strcpy(d, "ab");
	t_s("sobrescrita: d[2] e '\\0'? "); t_n(d[2] == 0);
	t_s(" d[3]="); write(1, &d[3], 1); t_s("\n");
	return (0);
}
