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
- Відповідає 1НФ, 2НФ та 3НФ;
- id;
- Всі колонки залежать від повного ключа. Унікальні колонки email та nickname є потенційними ключами, залежностей між неключовими колонками немає;
- 3НФ;
- Порушень немає (за умови, що колонка name зберігає відображуване ім'я, а не ПІБ);
- Немає;

#### Tasks (Viktoriia Umanets)
- Відповідає 1НФ та 2НФ;
- id;
- Всі колонки залежать від повного ключа. Окрім workspace_id, яка при заданій категорії має залежність від неключової колонки category_id;
- 2НФ;
- Порушення 3НФ через залежність workspace_id від category_id (таблиця task_categories вже містить workspace_id, що створює ризик аномалії);
- category_id -> workspace_id (через таблицю task_categories);

#### TaskCategory (Viktoriia Umanets)
- Відповідає 1НФ та 2НФ;
- id;
- Всі колонки залежать від повного ключа. Окрім user_id, яка при заданому workspace_id має залежність від неключової колонки workspace_id;
- 2НФ;
- Порушення 3НФ через залежність user_id від workspace_id (таблиця workspaces вже містить owner_id, що дублює власника та створює ризик аномалії);
- workspace_id -> user_id (через workspaces.owner_id);


Найвища НФ: [...]

> Пояснення
## Крок 1 -> 1НФ
**Проблеми, що перешкоджають дотриманню 1НФ:**

## Крок 2 -> 2НФ
**Проблеми, що перешкоджають дотриманню 2НФ:**

## Крок 3 -> 3НФ
**Проблеми, що перешкоджають дотриманню 3НФ:**
- Дублювання даних про workspace у `task_categories` (Kirill Prokoptsov)
- Зберігання назви пріоритету `priority_name` у `tasks`(Kirill Prokoptsov)

#### Дублювання даних про workspace у `task_categories` (Kirill Prokoptsov)
**Опис:**
У таблиці `task_categories` зберігаються колонки `workspace_name` та `workspace_description`, які залежать від неключової колонки `workspace_id`, а не напряму від `id`. Це створює транзитивну залежність `id` -> `workspace_id` -> (`workspace_name`, `workspace_description`) та дублює дані з таблиці `workspaces`.

**Як виправити:**
Видалити колонки `workspace_name` та `workspace_description` з таблиці `task_categories`, оскільки ці дані вже зберігаються у таблиці `workspaces` і доступні через зовнішній ключ `workspace_id`.

```sql
ALTER TABLE task_categories
    DROP COLUMN workspace_name,
    DROP COLUMN workspace_description;

```

**Що було змінено:**
- Було: `task_categories` містила зайві поля `workspace_name` та `workspace_description`, що призводило до аномалій оновлення при зміні назви чи опису workspace.
- Стало: у `task_categories` залишився лише зовнішній ключ `workspace_id`, який посилається на `workspaces(id)`. Таблиця відповідає 3НФ.

#### Зберігання назви пріоритету `priority_name` у `tasks` (Kirill Prokoptsov)
**Опис:**
У таблиці `tasks` поруч із числовим кодом `priority` зберігається текстова назва `priority_name`. Виникає транзитивна залежність `id` -> `priority` -> `priority_name`, через що назви пріоритетів дублюються в кожному рядку.

**Як виправити:**
Винести пріоритети в окрему таблицю-довідник `task_priorities`, перенести туди унікальні пари значень, видалити `priority_name` з `tasks` та зв'язати таблиці через зовнішній ключ `priority_id`.

```sql
CREATE TABLE IF NOT EXISTS task_priorities (
    id INTEGER PRIMARY KEY CHECK (id > 0),
    name VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO task_priorities (id, name)
SELECT DISTINCT priority, priority_name
FROM tasks
WHERE priority IS NOT NULL AND priority_name IS NOT NULL;

ALTER TABLE tasks DROP COLUMN priority_name;
ALTER TABLE tasks RENAME COLUMN priority TO priority_id;
ALTER TABLE tasks
    ADD CONSTRAINT fk_tasks_priority
    FOREIGN KEY (priority_id) REFERENCES task_priorities(id) ON DELETE SET NULL;

```

**Що було змінено:**
- Було: `tasks` зберігала одночасно `priority` та `priority_name`, що порушувало 3НФ і створювало ризик розсинхронізації назв пріоритетів.
- Стало: створено окрему таблицю `task_priorities(id, name)`, а в `tasks` залишився лише зовнішній ключ `priority_id`. Таблиця відповідає 3НФ.