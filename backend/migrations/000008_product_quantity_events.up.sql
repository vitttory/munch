ALTER TABLE products
    ADD COLUMN quantity NUMERIC(12, 3) NOT NULL DEFAULT 1,
    ADD COLUMN quantity_unit TEXT NOT NULL DEFAULT 'pcs',
    ADD COLUMN amount_per_unit NUMERIC(12, 3),
    ADD COLUMN amount_per_unit_unit TEXT,
    ADD COLUMN unit_label TEXT;

CREATE TABLE product_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    product_id UUID,
    event_type TEXT NOT NULL CHECK (event_type IN ('disposed', 'consumed')),
    product_name TEXT NOT NULL,
    category TEXT NOT NULL DEFAULT '',
    quantity NUMERIC(12, 3) NOT NULL DEFAULT 1,
    quantity_unit TEXT NOT NULL DEFAULT 'pcs',
    price NUMERIC(12, 2) NOT NULL DEFAULT 0,
    was_expired BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_product_events_user_created ON product_events (user_id, created_at DESC);
CREATE INDEX idx_product_events_user_type ON product_events (user_id, event_type, created_at DESC);
