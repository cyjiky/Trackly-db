CREATE TABLE IF NOT EXISTS habits (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(256) NOT NULL,
    description TEXT NULL,
    creator_id BIGINT NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    category_id BIGINT NULL REFERENCES habits_categories (id) ON DELETE SET NULL,
    timezone VARCHAR(32) NOT NULL DEFAULT 'Etc/UTC', -- IANA tz format --
    -- array_length(frequency_days, 1), where 1 stands for array dimension which length the function computes --
    frequency_days SMALLINT[] NOT NULL DEFAULT ARRAY[1, 2, 3, 4, 5, 6, 7] CHECK (
        array_ndims(frequency_days) = 1 AND
        cardinality(frequency_days) BETWEEN  1 AND 7
    ),
    status VARCHAR(16) NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'PAUSED', 'ARCHIVED', 'DRAFT', 'DROPPED', 'FAILED')),
    start_day DATE NULL,
    end_day DATE NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now() 
);


CREATE TABLE IF NOT EXISTS habits_categories (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    -- cascade deletion since habits categories are not related to collaborative work in workspaces --
    user_id BIGINT NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    name VARCHAR(256) NOT NULL,
    color VARCHAR(8) NOT NULL DEFAULT '#fff9e2', -- hexadecimal notation --
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at TIMESTAMPTZ NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


CREATE TABLE IF NOT EXISTS habit_completions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    habit_id BIGINT NOT NULL REFERENCES habits (id) ON DELETE CASCADE,
    local_timestamp TIMESTAMPTZ NOT NULL, -- the timezone can be accessed via habits table --
    completed_at TIMESTAMPTZ DEFAULT now(),
    actual_value SMALLINT NULL,
    note TEXT NULL,
    status VARCHAR(256) NOT NULL DEFAULT 'COMPLETED' CHECK (status IN ('COMPLETED', 'SKIPPED', 'MISSED', 'PARTIALLY_COMPLETED'))
);