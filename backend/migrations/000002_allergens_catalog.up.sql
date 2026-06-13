CREATE TABLE allergens (
    id SMALLSERIAL PRIMARY KEY,
    slug TEXT NOT NULL UNIQUE,
    label TEXT NOT NULL,
    sort_order SMALLINT NOT NULL
);

INSERT INTO allergens (slug, label, sort_order) VALUES
    ('milk', 'Milk', 1),
    ('gluten', 'Gluten', 2),
    ('soybeans', 'Soybeans', 3),
    ('eggs', 'Eggs', 4),
    ('tree_nuts', 'Tree nuts', 5),
    ('peanuts', 'Peanuts', 6),
    ('mustard', 'Mustard', 7),
    ('fish', 'Fish', 8),
    ('celery', 'Celery', 9),
    ('sesame_seeds', 'Sesame seeds', 10),
    ('crustaceans', 'Crustaceans', 11),
    ('molluscs', 'Molluscs', 12),
    ('lupin', 'Lupin', 13),
    ('sulfites', 'Sulfites', 14);

CREATE TABLE user_allergens (
    user_id UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    allergen_id SMALLINT NOT NULL REFERENCES allergens (id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, allergen_id)
);

CREATE INDEX idx_user_allergens_allergen ON user_allergens (allergen_id);

ALTER TABLE users DROP COLUMN allergens;
