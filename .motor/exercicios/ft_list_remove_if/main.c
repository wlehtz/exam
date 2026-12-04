#include "util.h"
#include "ft_list.h"
#include <stdlib.h>
#include <string.h>
void	ft_list_remove_if(t_list **begin_list, void *data_ref, int (*cmp)());
static t_list	*mk(char **w, int n)
{
	t_list	*head;
	t_list	*e;

	head = NULL;
	while (n-- > 0)
	{
		e = malloc(sizeof(t_list));
		e->data = w[n];
		e->next = head;
		head = e;
	}
	return (head);
}
static void	show(t_list *l)
{
	t_s("{");
	while (l)
	{
		t_s((char *)l->data);
		if (l->next)
			t_s(", ");
		l = l->next;
	}
	t_s("}\n");
}
static void	test(char **w, int n, char *ref)
{
	t_list	*l;
	t_list	*tmp;

	l = mk(w, n);
	show(l);
	ft_list_remove_if(&l, ref, strcmp);
	t_s("   remove \""); t_s(ref); t_s("\" -> ");
	show(l);
	while (l)
	{
		tmp = l->next;
		free(l);
		l = tmp;
	}
}
int	main(void)
{
	char	*a[] = {"a", "b", "a", "c", "a"};
	char	*b[] = {"x", "x", "x"};
	char	*c[] = {"um", "dois", "tres"};
	char	*d[] = {"b", "a", "a", "b"};

	test(a, 5, "a");
	test(b, 3, "x");
	test(c, 3, "quatro");
	test(c, 3, "tres");
	test(d, 4, "b");
	test(a, 0, "a");
	return (0);
}
