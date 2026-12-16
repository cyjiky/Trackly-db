CREATE TABLE IF NOT EXISTS habit_completions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    habit_id BIGINT NOT NULL REFERENCES habits (id) ON DELETE CASCADE,
    completed_at TIMESTAMPTZ DEFAULT now(),
    actual_value SMALLINT NULL,
    note TEXT NULL,
    status VARCHAR(256) NOT NULL DEFAULT 'COMPLETED' CHECK (status IN ('COMPLETED', 'SKIPPED', 'MISSED', 'PARTIALLY_COMPLETED'))
);


CREATE TABLE IF NOT EXISTS habits (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(256) NOT NULL,
    description TEXT NULL,
    creator_id BIGINT NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    category_id BIGINT NULL REFERENCES habits_categories (id) ON DELETE SET NULL,
    timezone VARCHAR(32) NOT NULL DEFAULT 'Etc/UTC', -- IANA tz format --
    status VARCHAR(16) NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'PAUSED', 'ARCHIVED', 'DRAFT', 'DROPPED', 'FAILED')),
    start_day DATE NULL,
    end_day DATE NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now() 
);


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
