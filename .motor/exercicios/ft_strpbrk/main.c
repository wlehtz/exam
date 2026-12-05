#include "util.h"
#include <stddef.h>
char	*ft_strpbrk(const char *s1, const char *s2);
static void	test(const char *s1, const char *s2)
{
	char	*r;

	r = ft_strpbrk(s1, s2);
	t_s("\""); t_s((char *)s1); t_s("\", \""); t_s((char *)s2); t_s("\" -> ");
	if (r == NULL)
		t_s("NULL\n");
	else
	{
		t_s("posicao "); t_n(r - s1); t_s("\n");
	}
}
int	main(void)
{
	test("hello world", "ow");
	test("hello", "xyz");
	test("", "abc");
	test("abc", "");
	test("abc", "c");
	test("Hello Mundo 7", " ");
	return (0);
}
