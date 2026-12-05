#include "util.h"
#include <stddef.h>
size_t	ft_strcspn(const char *s, const char *reject);
static void	test(const char *s, const char *r)
{
	t_s("\""); t_s((char *)s); t_s("\", \""); t_s((char *)r); t_s("\" -> ");
	t_n((long)ft_strcspn(s, r)); t_s("\n");
}
int	main(void)
{
	test("hello world", " ");
	test("hello world", "ol");
	test("hello", "xyz");
	test("", "abc");
	test("abc", "");
	test("abc", "a");
	test("Hello Mundo 7", "0123456789");
	return (0);
}
