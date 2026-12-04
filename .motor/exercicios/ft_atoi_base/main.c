#include "util.h"
int	ft_atoi_base(const char *str, int str_base);
static void	test(const char *s, int b)
{
	t_s("(\""); t_s((char *)s); t_s("\", "); t_n(b); t_s(") -> ");
	t_n(ft_atoi_base(s, b)); t_s("\n");
}
int	main(void)
{
	test("ff", 16);
	test("FF", 16);
	test("-ff", 16);
	test("12fdb3", 16);
	test("12FDB3", 16);
	test("101", 2);
	test("777", 8);
	test("19", 8);
	test("42", 10);
	test("-42", 10);
	test("", 10);
	test("0", 2);
	test("zz", 16);
	test("7fffffff", 16);
	return (0);
}
