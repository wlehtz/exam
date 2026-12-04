#include "util.h"
#include <stdlib.h>
char	**ft_split(char *str);
static void	test(char *show, char *s)
{
	char	**r;
	int		i;

	r = ft_split(s);
	t_s(show); t_s(" -> ");
	i = 0;
	while (r[i])
	{
		t_s("["); t_s(r[i]); t_s("]");
		free(r[i]);
		i++;
	}
	t_s(" ("); t_n(i); t_s(" palavras, termina em NULL)\n");
	free(r);
}
int	main(void)
{
	test("\"Hello World\"", "Hello World");
	test("\"  lots   of\\tspaces\\n\"", "  lots   of\tspaces\n");
	test("\"\"", "");
	test("\"   \\t\\n \"", "   \t\n ");
	test("\"single\"", "single");
	test("\"a b c d e\"", "a b c d e");
	test("\"\\tcomeca e termina\\n\"", "\tcomeca e termina\n");
	return (0);
}
