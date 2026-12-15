-- Mafia Online backend schema
-- PostgreSQL. Run only on the Iran-hosted production database.
-- The mobile app must never connect to PostgreSQL directly.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  phone_e164 VARCHAR(16) NOT NULL UNIQUE,
  phone_verified_at TIMESTAMPTZ NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'active'
    CHECK (status IN ('active', 'suspended', 'deleted')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS player_profiles (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  username VARCHAR(24) NOT NULL UNIQUE,
  display_name VARCHAR(32) NOT NULL,
  avatar_key VARCHAR(120),
  bio VARCHAR(180) NOT NULL DEFAULT '',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT username_format CHECK (username ~ '^[A-Za-z0-9_]{3,24}$'),
  CONSTRAINT display_name_not_empty CHECK (length(trim(display_name)) BETWEEN 1 AND 32)
);

CREATE TABLE IF NOT EXISTS otp_challenges (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  phone_e164 VARCHAR(16) NOT NULL,
  code_hash TEXT NOT NULL,
  expires_at TIMESTAMPTZ NOT NULL,
  attempts SMALLINT NOT NULL DEFAULT 0 CHECK (attempts BETWEEN 0 AND 6),
  consumed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS otp_phone_created_idx
  ON otp_challenges(phone_e164, created_at DESC);

CREATE TABLE IF NOT EXISTS wallets (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  coin_balance BIGINT NOT NULL DEFAULT 0 CHECK (coin_balance >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS game_results (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  room_id UUID NOT NULL,
  result VARCHAR(12) NOT NULL CHECK (result IN ('win', 'loss', 'draw')),
  points INTEGER NOT NULL DEFAULT 0 CHECK (points >= 0),
  completed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS game_results_user_idx
  ON game_results(user_id, completed_at DESC);
CREATE INDEX IF NOT EXISTS game_results_leaderboard_idx
  ON game_results(completed_at DESC, points DESC);

CREATE TABLE IF NOT EXISTS store_products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sku VARCHAR(64) NOT NULL UNIQUE,
  title VARCHAR(80) NOT NULL,
  description VARCHAR(240) NOT NULL DEFAULT '',
  category VARCHAR(20) NOT NULL
    CHECK (category IN ('avatar', 'frame', 'sticker', 'gift')),
  image_key VARCHAR(160),
  price_coins BIGINT NOT NULL CHECK (price_coins >= 0),
  is_active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS user_inventory (
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES store_products(id),
  acquired_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, product_id)
);

CREATE TABLE IF NOT EXISTS wallet_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  amount BIGINT NOT NULL CHECK (amount <> 0),
  reason VARCHAR(24) NOT NULL
    CHECK (reason IN ('purchase', 'game_reward', 'admin_adjustment', 'refund')),
  reference_id UUID,
  idempotency_key VARCHAR(80) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, idempotency_key)
);

-- Aggregate ranking data; only completed game results contribute.
CREATE OR REPLACE VIEW player_leaderboard AS
SELECT
  u.id AS user_id,
  p.username,
  p.display_name,
  COUNT(g.id)::BIGINT AS games_played,
  COUNT(g.id) FILTER (WHERE g.result = 'win')::BIGINT AS wins,
  COALESCE(SUM(g.points), 0)::BIGINT AS total_points,
  CASE WHEN COUNT(g.id) = 0 THEN 0
       ELSE ROUND(100.0 * COUNT(g.id) FILTER (WHERE g.result = 'win') / COUNT(g.id), 1)
  END AS win_rate
FROM users u
JOIN player_profiles p ON p.user_id = u.id
LEFT JOIN game_results g ON g.user_id = u.id
WHERE u.status = 'active'
GROUP BY u.id, p.username, p.display_name;

-- Purchases must run in a single database transaction in the backend:
-- 1) SELECT wallet FOR UPDATE
-- 2) verify product is active and user does not already own it
-- 3) UPDATE wallet with balance >= price condition
-- 4) INSERT inventory row and wallet_transactions row with idempotency key
-- 5) COMMIT. Never trust a client-supplied balance or price.
