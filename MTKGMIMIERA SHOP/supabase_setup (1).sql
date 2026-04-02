-- ============================================================
-- MTKGMIMIERAS – Supabase Database Setup
-- Run this in your Supabase SQL Editor
-- ============================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ─── USERS PROFILE TABLE ────────────────────────────────────
CREATE TABLE IF NOT EXISTS profiles (
  id           UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  full_name    TEXT,
  phone        TEXT,
  created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ─── ADDRESSES TABLE ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS addresses (
  id           UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id      UUID REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
  label        TEXT DEFAULT 'Home',       -- Home / Work / Site
  full_name    TEXT NOT NULL,
  phone        TEXT NOT NULL,
  line1        TEXT NOT NULL,
  line2        TEXT,
  city         TEXT NOT NULL,
  state        TEXT NOT NULL,
  pincode      TEXT NOT NULL,
  is_default   BOOLEAN DEFAULT FALSE,
  created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ─── ORDERS TABLE ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
  id              UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id         UUID REFERENCES profiles(id) ON DELETE SET NULL,
  address_id      UUID REFERENCES addresses(id) ON DELETE SET NULL,
  items           JSONB NOT NULL DEFAULT '[]',
  total_amount    NUMERIC(12,2) NOT NULL,
  payment_method  TEXT NOT NULL,           -- upi | card | netbanking | cod
  payment_status  TEXT DEFAULT 'pending',  -- pending | paid | failed
  status          TEXT DEFAULT 'placed',   -- placed | confirmed | processing | dispatched | in_transit | out_for_delivery | delivered | cancelled
  tracking_id     TEXT,
  placed_at       TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ─── ROW LEVEL SECURITY ─────────────────────────────────────
ALTER TABLE profiles  ENABLE ROW LEVEL SECURITY;
ALTER TABLE addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders    ENABLE ROW LEVEL SECURITY;

-- Profiles: users can only see/edit their own
CREATE POLICY "profiles_self" ON profiles
  FOR ALL USING (auth.uid() = id);

-- Addresses: users can only see/edit their own
CREATE POLICY "addresses_self" ON addresses
  FOR ALL USING (auth.uid() = user_id);

-- Orders: users can only see their own
CREATE POLICY "orders_self" ON orders
  FOR ALL USING (auth.uid() = user_id);

-- ─── AUTO-CREATE PROFILE ON SIGNUP ──────────────────────────
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  INSERT INTO profiles (id, full_name)
  VALUES (NEW.id, NEW.raw_user_meta_data->>'full_name');
  RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- ─── DONE ───────────────────────────────────────────────────
-- After running this SQL:
-- 1. Go to Supabase > Authentication > Settings
-- 2. Set Site URL to your domain
-- 3. Copy your Project URL and anon key into supabase.config.js
