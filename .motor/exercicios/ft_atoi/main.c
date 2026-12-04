#include "util.h"
int	ft_atoi(const char *str);
static void	test(char *show, const char *s)
{
	t_s(show); t_s(" -> "); t_n(ft_atoi(s)); t_s("\n");
}
int	main(void)
{
	test("\"42\"", "42");
	test("\"   -42\"", "   -42");
	test("\"+17\"", "+17");
	test("\"\\t\\n\\v\\f\\r 123abc\"", "\t\n\v\f\r 123abc");
	test("\"--5\"", "--5");
	test("\"+-5\"", "+-5");
	test("\"-2147483648\"", "-2147483648");
	test("\"2147483647\"", "2147483647");
	test("\"abc\"", "abc");
	test("\"\"", "");
	test("\" - 5\"", " - 5");
	test("\"0042\"", "0042");
	test("\"12 34\"", "12 34");
	test("\"-0\"", "-0");
	return (0);
}
