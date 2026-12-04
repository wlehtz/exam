#include "util.h"
#include "list.h"
#include <stdlib.h>
t_list	*sort_list(t_list *lst, int (*cmp)(int, int));
static int	asc(int a, int b)
{
	return (a <= b);
}
static int	desc(int a, int b)
{
	return (a >= b);
}
static void	test(int *v, int n, int (*cmp)(int, int), char *nome)
{
	t_list	*head;
	t_list	*e;
	int		i;

	head = NULL;
	i = n;
	while (i-- > 0)
	{
		e = malloc(sizeof(t_list));
		e->data = v[i];
		e->next = head;
		head = e;
	}
	t_tab(v, n);
	head = sort_list(head, cmp);
	t_s("   "); t_s(nome); t_s(" -> {");
	while (head)
	{
		t_n(head->data);
		if (head->next)
			t_s(", ");
		e = head->next;
		free(head);
		head = e;
	}
	t_s("}\n");
}
int	main(void)
{
	int	a[] = {3, 1, 2, 5, 4};
	int	b[] = {7};
	int	c[] = {2, 2, 1, 1, 3, -5};
	int	d[] = {-2147483648, 2147483647, 0};

	test(a, 5, asc, "crescente");
	test(a, 5, desc, "decrescente");
	test(b, 1, asc, "crescente");
	test(c, 6, asc, "crescente");
	test(d, 3, desc, "decrescente");
	return (0);
}
