#include "util.h"
#include <stddef.h>
size_t	ft_strspn(const char *s, const char *accept);
static void	test(const char *s, const char *a)
{
	t_s("\""); t_s((char *)s); t_s("\", \""); t_s((char *)a); t_s("\" -> ");
	t_n((long)ft_strspn(s, a)); t_s("\n");
}
int	main(void)
{
	test("hello world", "hel");
	test("123abc", "0123456789");
	test("abc", "xyz");
	test("", "abc");
	test("abc", "");
	test("aaaa", "a");
	test("   x", " ");
	return (0);
}
