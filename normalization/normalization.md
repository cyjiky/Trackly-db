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
- Порушення 1НФ для **Habits** через `frequency_days` (Yehor Romanov)

#### Порушення 1НФ для **Habits** через `frequency_days` (Yehor Romanov)

**Oпис:** колонка `frequency_days` порушує 1НФ, бо, комірка перетину довільної колонки та рядку має декілька значень. Тобто, у неї записується список.

**Як виправити:**
Створити нову таблицю WeekDays та допоміжну HabitsWeekDays для зв'язку M2M (щоб виключити дублюваня даних).
Це дозволить позбавитися списків та дублювання назв днів тижня.

```sql
CREATE TABLE IF NOT EXISTS weekdays (
    weekday SMALLINT NOT NULL PRIMARY KEY,
    name VARCHAR(9) NOT NULL
);

CREATE TABLE IF NOT EXISTS habit_weekdays (
    habit_id BIGINT NOT NULL REFERENCES habits (id) ON DELETE CASCADE,
    weekday SMALLINT NOT NULL REFERENCES weekdays (weekday) ON DELETE CASCADE,

    PRIMARY KEY (habit_id, weekday)
);

INSERT INTO weekdays (
    weekday, name
) VALUES
    (1, 'Monday'),
    (2, 'Tuesday'),
    (3, 'Wednesday'),
    (4, 'Thursday'),
    (5, 'Friday'),
    (6, 'Saturday'),
    (7, 'Sunday');

ALTER TABLE habits
DROP COLUMN frequency_days;
```

**Що було змінено:** додано дві нові таблиці Weekdays та HabitWeekdays, прибрано колонку `frequency_days` в habits. Додано в WeekDays дані про дні тижнів.


## Крок 2 -> 2НФ
**Проблеми, що перешкоджають дотриманню 2НФ:**


## Крок 3 -> 3НФ
**Проблеми, що перешкоджають дотриманню 3НФ:**
- Порушення 3НФ через `local_timestamp` у HabitsCompletions (Yehor Romanov)

#### Порушення 3НФ через `local_timestamp` у HabitsCompletions (Yehor Romanov)

**Oпис:** `local_timestamp` є похідною колонки `timezone` у habits, що є залежність від неключової колонки. Це дублювання даних, що спричиняє десинхронізацію при зміні `timezone` лише у habits.

**Як виправити:** якщо `local_timestamp` можна легко отримати з `habits.timezone`, її варто видалити з таблиці HabitsCompletions.

```sql
ALTER TABLE habit_completions
DROP COLUMN local_timestamp;
```

**Що було змінено:** видалено колонку `local_timestamp` з HabitsCompletions.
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