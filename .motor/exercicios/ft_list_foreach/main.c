#include "util.h"
#include "ft_list.h"
#include <stddef.h>
void	ft_list_foreach(t_list *begin_list, void (*f)(void *));
static void	show(void *d)
{
	t_s("["); t_s((char *)d); t_s("]");
}
static void	plus1(void *d)
{
	*(int *)d += 1;
}
int	main(void)
{
	t_list	n[4];
	char	*w[] = {"um", "dois", "tres", "quatro"};
	int		v[4] = {1, 2, 3, 4};
	int		i;

	i = -1;
	while (++i < 4)
	{
		n[i].data = w[i];
		n[i].next = (i < 3) ? &n[i + 1] : NULL;
	}
	ft_list_foreach(&n[0], show); t_s("\n");
	ft_list_foreach(&n[3], show); t_s("\n");
	ft_list_foreach(NULL, show); t_s("(lista vazia)\n");
	i = -1;
	while (++i < 4)
		n[i].data = &v[i];
	ft_list_foreach(&n[0], plus1);
	t_tab(v, 4);
	return (0);
}
