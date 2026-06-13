CREATE TABLE saved_recipes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    prep_time TEXT NOT NULL DEFAULT '30 min',
    ingredient_badges JSONB NOT NULL DEFAULT '[]',
    money_saved NUMERIC(12, 2) NOT NULL DEFAULT 0,
    color_value BIGINT NOT NULL DEFAULT 0,
    complexity TEXT NOT NULL DEFAULT 'medium',
    icon_name TEXT NOT NULL DEFAULT 'manual',
    steps JSONB NOT NULL DEFAULT '[]',
    source TEXT NOT NULL DEFAULT 'ai',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_saved_recipes_user_updated ON saved_recipes (user_id, updated_at DESC);
