#include "util.h"
char	*ft_strrev(char *str);
static void	test(char *s)
{
	char	*r;

	t_s("\""); t_s(s); t_s("\" -> ");
	r = ft_strrev(s);
	t_s("\""); t_s(s); t_s("\" retorno==str: "); t_n(r == s); t_s("\n");
}
int	main(void)
{
	char	a[] = "Hello";
	char	b[] = "";
	char	c[] = "ab";
	char	d[] = "a";
	char	e[] = "Hello Mundo 7";

	test(a);
	test(b);
	test(c);
	test(d);
	test(e);
	return (0);
}
