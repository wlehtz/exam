#include "util.h"
#include <stdlib.h>
char	*ft_strdup(char *src);
static void	test(char *s)
{
	char	*d;

	d = ft_strdup(s);
	t_s("\""); t_s(s); t_s("\" -> \""); t_s(d);
	t_s("\" ponteiro novo: "); t_n(d != s); t_s("\n");
	free(d);
}
int	main(void)
{
	char	buf[6];
	char	*d;

	test("Hello");
	test("");
	test("Hello Mundo 7");
	buf[0] = 'a'; buf[1] = 'b'; buf[2] = 'c'; buf[3] = 0;
	d = ft_strdup(buf);
	buf[0] = 'X';
	t_s("copia independente: "); t_s(d); t_s("\n");
	free(d);
	return (0);
}
