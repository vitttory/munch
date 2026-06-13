DROP TABLE IF EXISTS product_events;

ALTER TABLE products
    DROP COLUMN IF EXISTS quantity,
    DROP COLUMN IF EXISTS quantity_unit,
    DROP COLUMN IF EXISTS amount_per_unit,
    DROP COLUMN IF EXISTS amount_per_unit_unit,
    DROP COLUMN IF EXISTS unit_label;
