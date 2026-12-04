#include "util.h"
void	ft_putstr(char *str);
int	main(void)
{
	t_s("["); ft_putstr("Hello World"); t_s("]\n");
	t_s("["); ft_putstr(""); t_s("]\n");
	t_s("["); ft_putstr("tab\there"); t_s("]\n");
	t_s("["); ft_putstr("linha\nnova"); t_s("]\n");
	t_s("["); ft_putstr("a"); t_s("]\n");
	return (0);
}
