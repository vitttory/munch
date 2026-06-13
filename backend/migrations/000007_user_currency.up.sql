ALTER TABLE users
    ADD COLUMN currency TEXT NOT NULL DEFAULT 'USD';

ALTER TABLE users
    ADD CONSTRAINT users_currency_check CHECK (currency IN ('USD', 'UAH'));
