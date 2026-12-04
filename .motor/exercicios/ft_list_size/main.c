#include "util.h"
#include "ft_list.h"
#include <stddef.h>
int	ft_list_size(t_list *begin_list);
int	main(void)
{
	t_list	n[5];
	int		i;

	i = 0;
	while (i < 5)
	{
		n[i].data = NULL;
		n[i].next = (i < 4) ? &n[i + 1] : NULL;
		i++;
	}
	t_s("lista de 5 -> "); t_n(ft_list_size(&n[0])); t_s("\n");
	t_s("lista de 3 -> "); t_n(ft_list_size(&n[2])); t_s("\n");
	t_s("lista de 1 -> "); t_n(ft_list_size(&n[4])); t_s("\n");
	t_s("lista vazia (NULL) -> "); t_n(ft_list_size(NULL)); t_s("\n");
	return (0);
}
