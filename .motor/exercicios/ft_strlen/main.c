#include "util.h"
int	ft_strlen(char *str);
int	main(void)
{
	t_s("\"Hello\" -> "); t_n(ft_strlen("Hello")); t_s("\n");
	t_s("\"\" -> "); t_n(ft_strlen("")); t_s("\n");
	t_s("\"a\" -> "); t_n(ft_strlen("a")); t_s("\n");
	t_s("\"com espacos  \" -> "); t_n(ft_strlen("com espacos  ")); t_s("\n");
	t_s("\"tab\\t\\n\" -> "); t_n(ft_strlen("tab\t\n")); t_s("\n");
	return (0);
}
