#include "util.h"
int	ft_count_char(char *str, char c);
static void	test(char *s, char c)
{
	t_s("ft_count_char(\""); t_s(s); t_s("\", '"); write(1, &c, 1);
	t_s("') -> "); t_n(ft_count_char(s, c)); t_s("\n");
}
int	main(void)
{
	test("banana", 'a');
	test("", 'x');
	test("hello", 'z');
	test("aaaa", 'a');
	test("Piscina 42", ' ');
	test("AaAa", 'A');
	return (0);
}
