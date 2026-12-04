#include "util.h"
void	ft_putstr_rev(char *str);
static void	test(char *s)
{
	t_s("\""); t_s(s); t_s("\" -> [");
	ft_putstr_rev(s);
	t_s("]\n");
}
int	main(void)
{
	test("abc");
	test("");
	test("Hello World");
	test("a");
	test("42");
	return (0);
}
