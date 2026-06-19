CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email         TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    name          TEXT NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE tarot_cards (
    id               INT PRIMARY KEY,                 -- Major Arcana number 0..21
    name_en          TEXT NOT NULL,
    name_th          TEXT NOT NULL,
    arcana           TEXT NOT NULL DEFAULT 'major',
    upright_meaning  TEXT NOT NULL,
    reversed_meaning TEXT NOT NULL,
    image_key        TEXT NOT NULL,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE tarot_readings (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    question        TEXT NOT NULL,
    category        TEXT NOT NULL CHECK (category IN ('love','career','finance','health')),
    overall_reading TEXT NOT NULL DEFAULT '',
    opportunities   TEXT NOT NULL DEFAULT '',
    risks           TEXT NOT NULL DEFAULT '',
    advice          TEXT NOT NULL DEFAULT '',
    lucky_color     TEXT NOT NULL DEFAULT '',
    lucky_number    TEXT NOT NULL DEFAULT '',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE reading_cards (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reading_id  UUID NOT NULL REFERENCES tarot_readings(id) ON DELETE CASCADE,
    card_id     INT NOT NULL REFERENCES tarot_cards(id),
    position    SMALLINT NOT NULL,
    is_reversed BOOLEAN NOT NULL DEFAULT false
);

CREATE INDEX idx_readings_user_created ON tarot_readings (user_id, created_at DESC);
CREATE INDEX idx_reading_cards_reading ON reading_cards (reading_id);
