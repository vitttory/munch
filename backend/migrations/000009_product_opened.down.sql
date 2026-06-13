ALTER TABLE products
    DROP COLUMN IF EXISTS opened_at,
    DROP COLUMN IF EXISTS is_opened;
