#include "util.h"
int	ft_strcmp(char *s1, char *s2);
static void	test(char *a, char *b)
{
	int	r;

	r = ft_strcmp(a, b);
	t_s("\""); t_s(a); t_s("\" vs \""); t_s(b); t_s("\" -> ");
	if (r < 0)
		t_s("negativo\n");
	else if (r > 0)
		t_s("positivo\n");
	else
		t_s("zero\n");
}
int	main(void)
{
	char	hi[2];

	test("abc", "abc");
	test("abc", "abd");
	test("abd", "abc");
	test("", "");
	test("", "a");
	test("a", "");
	test("abc", "abcd");
	test("abcd", "abc");
	test("Hello", "hello");
	hi[0] = (char)200;
	hi[1] = 0;
	test(hi, "a");
	return (0);
}
