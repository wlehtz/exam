#include "util.h"
#include "list.h"
#include <stddef.h>
int	cycle_detector(const t_list *list);
int	main(void)
{
	t_list	n[6];
	int		i;

	i = -1;
	while (++i < 6)
	{
		n[i].data = i;
		n[i].next = (i < 5) ? &n[i + 1] : NULL;
	}
	t_s("sem ciclo (6) -> "); t_n(cycle_detector(&n[0])); t_s("\n");
	t_s("lista vazia -> "); t_n(cycle_detector(NULL)); t_s("\n");
	n[5].next = &n[2];
	t_s("ciclo 5->2 -> "); t_n(cycle_detector(&n[0])); t_s("\n");
	n[5].next = &n[5];
	t_s("ciclo 5->5 -> "); t_n(cycle_detector(&n[0])); t_s("\n");
	n[0].next = &n[0];
	t_s("1 elemento apontando para si -> "); t_n(cycle_detector(&n[0]));
	t_s("\n");
	n[0].next = NULL;
	t_s("1 elemento -> "); t_n(cycle_detector(&n[0])); t_s("\n");
	return (0);
}
