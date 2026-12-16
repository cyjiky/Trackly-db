Стан бази даних

####TaskCategories (Kirill Prokoptsov)

Відповідає 1НФ та 2НФ;

id;

Так як id не композитний, то всі колонки залежать від повного ключа. Окрім workspace_name та workspace_description, які мають функціональну залежність від неключової колонки workspace_id;

2НФ;

Порушення 3НФ через колонки workspace_name та workspace_description, залежать від неключової колонки workspace_id та дублюють дані з workspaces;

workspace_id -> workspace_name, workspace_description;

####Tasks (Kirill Prokoptsov)

Відповідає 1НФ та 2НФ;

id;

Так як id не композитний, то всі колонки залежать від повного ключа. Окрім priority_name, яка має функціональну залежність від неключової колонки priority;

2НФ;

Порушення 3НФ через колонку priority_name, залежить від неключової колонки priority, що створює дублювання назв пріоритетів;

priority -> priority_name;