# Стан бази даних

```
TableName (Ім'я Прізвище)
- відповідність нормальним формам (НФ);
- визначити ID (ідентифікаційний ключ, або просто PK >у нашому випадку);
- як кожен стовпець залежить від ID;
- порушення НФ;
- функціональні залежності (наприклад, user_id -> timezone у таблиці habits або порушення 3НФ).
```

#### Habits (Yehor Romanov)

- Не відповідає жодній нормальній формі;
- `id`;
- Так як id не композитний, то всі колонки залежать від повного ключа. Окрім `timezones`, яка має функціональну залежність від колонки `creator_id`;
- Не відповідає жодній нормальній формі;
- Колонка frequency_days порушує 1НФ, бо зберігає список з декількох елементів; Порушення 3НФ через колонку `timezones`, залежить від неключової колонки `creator_id`;
- `user_id` -> `timezone`;

#### HabitsCategories (Yehor Romanov)

- Відповідає 1НФ, 2НФ та 3НФ;
- `id`;
- Так як `id` не композитний, то всі колонки залежать від повного ключа.
- 3НФ;
- Порушень немає;
- Немає

#### HabitsCompletions (Yehor Romanov)

- Відповідає 1НФ та 2НФ;
- id;
- Так як id не композитний, то всі колонки залежать від повного ключа. Окрім local_timestamp, яка обчислюється з timezone звички, тобто має функціональну залежність від неключових колонок completed_at та habit_id;
- 2НФ;
- Порушення 3НФ через колонку `local_timestamp`, вона є похідною від `habits.timezone`, а отже дублює дані та може потребувати синхронізації при зміні `habits.timezone`;
- `habit_id` -> `local_timestamp`; `habit_id` -> `timezone` (через таблицю `habits`);

#### TaskCategories (Kirill Prokoptsov)

- Відповідає 1НФ та 2НФ;
- id;
- Так як id не композитний, то всі колонки залежать від повного ключа. Окрім workspace_name та workspace_description, які мають функціональну залежність від неключової колонки workspace_id;
- 2НФ;
- Порушення 3НФ через колонки workspace_name та workspace_description, залежать від неключової колонки workspace_id та дублюють дані з workspaces;
  workspace_id -> workspace_name, workspace_description;

#### Tasks (Kirill Prokoptsov)

- Відповідає 1НФ та 2НФ;
- id;
- Так як id не композитний, то всі колонки залежать від повного ключа. Окрім priority_name, яка має функціональну залежність від неключової колонки priority;
- 2НФ;
- Порушення 3НФ через колонку priority_name, залежить від неключової колонки priority, що створює дублювання назв пріоритетів;

- priority -> priority_name;
- Найвища НФ: [...]

#### Users (Viktoriia Umanets)

- Відповідає 1НФ та 2НФ;
- id;
- Всі колонки залежать від повного ключа. Окрім phonenumber_area, яка має транзитивну залежність від неключової колонки phone_number;
- 2НФ;
- Порушення 3НФ через залежність phonenumber_area від неключової колонки phone_number (код регіону вже визначається номером телефону);
- phone_number -> phonenumber_area;

#### Workspaces (Viktoriia Umanets)

- Відповідає 1НФ, 2НФ та 3НФ;
- id;
- Всі колонки залежать від повного ключа, залежностей між неключовими колонками всередині таблиці немає;
- 3НФ;
- Порушень НФ всередині таблиці немає, але колонка owner_id дублює власника з таблиці workspace_members (OWNER). Потрібно прибрати owner_id та залишити один запис із роллю 'OWNER' у workspace_members;
- id -> owner_id (дублює запис із роллю 'OWNER' у таблиці workspace_members);

#### WorkspaceMembers (Viktoriia Umanets)

- Відповідає 1НФ;
- (user_id, workspace_id);
- Колонки role, status та joined_at залежать від повного композитного ключа (user_id, workspace_id). Окрім username та email, які мають залежність лише від частини ключа user_id;
- 1НФ;
- Порушення 2НФ через часткову залежність неключових колонок username та email від частини композитного ключа user_id (дані користувача дублюються з таблиці users);
- user_id -> username, email;

Найвища НФ: [...]

> Пояснення

## Крок 1 -> 1НФ

**Проблеми, що перешкоджають дотриманню 1НФ:**

**Як виправити:**

**ALTER TABLE:**

**Що було змінено:** порівняння старого та нового стану.

## Крок 2 -> 2НФ

**Проблеми, що перешкоджають дотриманню 2НФ:**

- Порушення 2НФ через username та email у WorkspaceMembers (Viktoriia Umanets)

#### Порушення 2НФ через username та email у WorkspaceMembers (Viktoriia Umanets)

**Опис:** username та email залежать лише від частини композитного ключа user_id. Це дублює дані з users і створює ризик розсинхронізації

**Як виправити:** видалити username та email з WorkspaceMembers, оскільки їх можна отримати з users за user_id

```sql
ALTER TABLE workspace_members
DROP COLUMN username,
DROP COLUMN email;
```

**Що було змінено:** видалено колонки username та email з WorkspaceMembers

## Крок 3 -> 3НФ

**Проблеми, що перешкоджають дотриманню 3НФ:**

- Порушення 3НФ через phonenumber_area у Users (Viktoriia Umanets)
- Дублювання owner_id у Workspaces (Viktoriia Umanets)

#### Порушення 3НФ через phonenumber_area у Users (Viktoriia Umanets)

**Опис:** phonenumber_area транзитивно залежить від неключової колонки phone_number. Код регіону вже є в номері телефону, що створює дублювання даних

**Як виправити:** видалити phonenumber_area з Users, оскільки регіон визначається з phone_number

```sql
ALTER TABLE users
DROP COLUMN phonenumber_area;
```

**Що було змінено:** видалено колонку phonenumber_area з Users

#### Дублювання owner_id у Workspaces (Viktoriia Umanets)

**Опис:** owner_id дублює власника з workspace_members (роль 'OWNER'). Це створює ризик розсинхронізації даних

**Як виправити:** видалити owner_id з Workspaces та залишити лише один запис із роллю 'OWNER' на простір у WorkspaceMembers

```sql
ALTER TABLE workspaces
DROP COLUMN owner_id;

CREATE UNIQUE INDEX uq_workspace_owner
ON workspace_members(workspace_id)
WHERE role = 'OWNER';
```

**Що було змінено:** видалено owner_id з Workspaces та додано частковий унікальний індекс на роль 'OWNER' у WorkspaceMembers