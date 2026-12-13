-- =====================================================================
-- KostKu - Skema database PostgreSQL (aplikasi manajemen kost & kontrakan)
-- Jalankan: psql -d kostku -f schema.sql
-- =====================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";   -- gen_random_uuid()

-- ---------- ENUM ----------
CREATE TYPE user_role         AS ENUM ('owner', 'staff', 'tenant');
CREATE TYPE property_type     AS ENUM ('kost', 'kontrakan');
CREATE TYPE room_status       AS ENUM ('available', 'occupied', 'maintenance');
CREATE TYPE contract_status   AS ENUM ('active', 'ended', 'terminated');
CREATE TYPE deposit_status    AS ENUM ('held', 'refunded', 'forfeited');
CREATE TYPE invoice_status    AS ENUM ('unpaid', 'partial', 'paid', 'overdue', 'void');
CREATE TYPE invoice_item_type AS ENUM ('rent', 'electricity', 'water', 'penalty', 'other');
CREATE TYPE payment_method    AS ENUM ('cash', 'transfer', 'ewallet');
CREATE TYPE payment_status    AS ENUM ('pending', 'verified', 'rejected');
CREATE TYPE complaint_status  AS ENUM ('open', 'in_progress', 'resolved', 'closed');
CREATE TYPE priority_level    AS ENUM ('low', 'medium', 'high');

-- ---------- Trigger updated_at ----------
CREATE OR REPLACE FUNCTION set_updated_at() RETURNS trigger AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ---------- users ----------
CREATE TABLE users (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name           VARCHAR(120) NOT NULL,
  email          VARCHAR(160) NOT NULL UNIQUE,
  phone          VARCHAR(20),
  password_hash  TEXT NOT NULL,
  role           user_role NOT NULL DEFAULT 'owner',
  avatar_url     TEXT,
  fcm_token      TEXT,
  is_active      BOOLEAN NOT NULL DEFAULT TRUE,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ---------- properties ----------
CREATE TABLE properties (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id     UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  name         VARCHAR(150) NOT NULL,
  type         property_type NOT NULL DEFAULT 'kost',
  address      TEXT NOT NULL,
  city         VARCHAR(80),
  description  TEXT,
  photo_url    TEXT,
  due_day      SMALLINT NOT NULL DEFAULT 1 CHECK (due_day BETWEEN 1 AND 28),
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_properties_owner ON properties(owner_id);

-- ---------- property_staff (N:M users staff <-> properties) ----------
CREATE TABLE property_staff (
  property_id  UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
  user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (property_id, user_id)
);

-- ---------- rooms (kamar kost atau unit kontrakan) ----------
CREATE TABLE rooms (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  property_id    UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
  name           VARCHAR(50) NOT NULL,               -- mis. "A-01"
  floor          SMALLINT,
  size_m2        NUMERIC(6,2),
  price_monthly  NUMERIC(12,2) NOT NULL CHECK (price_monthly >= 0),
  deposit_amount NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (deposit_amount >= 0),
  status         room_status NOT NULL DEFAULT 'available',
  photo_url      TEXT,
  notes          TEXT,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (property_id, name)
);
CREATE INDEX idx_rooms_property_status ON rooms(property_id, status);

-- ---------- facilities & room_facilities ----------
CREATE TABLE facilities (
  id    SERIAL PRIMARY KEY,
  name  VARCHAR(80) NOT NULL UNIQUE                  -- AC, Kamar mandi dalam, WiFi, ...
);

CREATE TABLE room_facilities (
  room_id      UUID NOT NULL REFERENCES rooms(id) ON DELETE CASCADE,
  facility_id  INT  NOT NULL REFERENCES facilities(id) ON DELETE CASCADE,
  PRIMARY KEY (room_id, facility_id)
);

-- ---------- tenants (profil penyewa; akun login bersifat opsional) ----------
CREATE TABLE tenants (
  id                      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id                UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  user_id                 UUID UNIQUE REFERENCES users(id) ON DELETE SET NULL,
  full_name               VARCHAR(120) NOT NULL,
  phone                   VARCHAR(20) NOT NULL,
  id_number               VARCHAR(32),               -- NIK: data sensitif, enkripsi di level aplikasi
  id_photo_url            TEXT,                      -- foto KTP: simpan di bucket privat
  occupation              VARCHAR(100),
  emergency_contact_name  VARCHAR(120),
  emergency_contact_phone VARCHAR(20),
  notes                   TEXT,
  created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at              TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_tenants_owner ON tenants(owner_id);

-- ---------- contracts ----------
CREATE TABLE contracts (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id         UUID NOT NULL REFERENCES rooms(id)   ON DELETE RESTRICT,
  tenant_id       UUID NOT NULL REFERENCES tenants(id) ON DELETE RESTRICT,
  start_date      DATE NOT NULL,
  end_date        DATE NOT NULL,
  rent_price      NUMERIC(12,2) NOT NULL CHECK (rent_price >= 0),   -- harga disepakati per bulan
  deposit_amount  NUMERIC(12,2) NOT NULL DEFAULT 0,
  deposit_status  deposit_status NOT NULL DEFAULT 'held',
  status          contract_status NOT NULL DEFAULT 'active',
  document_url    TEXT,
  notes           TEXT,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (end_date > start_date)
);
-- satu kamar hanya boleh punya satu kontrak aktif
CREATE UNIQUE INDEX uq_contracts_one_active_per_room
  ON contracts(room_id) WHERE status = 'active';
CREATE INDEX idx_contracts_tenant ON contracts(tenant_id);
CREATE INDEX idx_contracts_end_date ON contracts(end_date) WHERE status = 'active';

-- ---------- invoices ----------
CREATE TABLE invoices (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  contract_id    UUID NOT NULL REFERENCES contracts(id) ON DELETE RESTRICT,
  invoice_number VARCHAR(30) NOT NULL UNIQUE,        -- mis. INV-202612-0001
  period_start   DATE NOT NULL,
  period_end     DATE NOT NULL,
  issue_date     DATE NOT NULL DEFAULT CURRENT_DATE,
  due_date       DATE NOT NULL,
  total_amount   NUMERIC(12,2) NOT NULL DEFAULT 0,
  paid_amount    NUMERIC(12,2) NOT NULL DEFAULT 0,
  status         invoice_status NOT NULL DEFAULT 'unpaid',
  notes          TEXT,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (contract_id, period_start)                 -- cegah invoice ganda per periode
);
CREATE INDEX idx_invoices_status_due ON invoices(status, due_date);

CREATE TABLE invoice_items (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id  UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
  type        invoice_item_type NOT NULL DEFAULT 'rent',
  description VARCHAR(200) NOT NULL,
  quantity    NUMERIC(10,2) NOT NULL DEFAULT 1,
  unit_price  NUMERIC(12,2) NOT NULL,
  amount      NUMERIC(12,2) GENERATED ALWAYS AS (quantity * unit_price) STORED
);
CREATE INDEX idx_invoice_items_invoice ON invoice_items(invoice_id);

-- ---------- payments ----------
CREATE TABLE payments (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  invoice_id   UUID NOT NULL REFERENCES invoices(id) ON DELETE RESTRICT,
  amount       NUMERIC(12,2) NOT NULL CHECK (amount > 0),
  method       payment_method NOT NULL DEFAULT 'transfer',
  status       payment_status NOT NULL DEFAULT 'pending',
  paid_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  proof_url    TEXT,
  note         TEXT,
  created_by   UUID REFERENCES users(id) ON DELETE SET NULL,
  verified_by  UUID REFERENCES users(id) ON DELETE SET NULL,
  verified_at  TIMESTAMPTZ,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_payments_invoice ON payments(invoice_id);

-- ---------- expenses ----------
CREATE TABLE expenses (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  property_id  UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
  category     VARCHAR(50) NOT NULL,                 -- listrik, air, perbaikan, kebersihan, gaji
  description  TEXT,
  amount       NUMERIC(12,2) NOT NULL CHECK (amount > 0),
  spent_at     DATE NOT NULL DEFAULT CURRENT_DATE,
  receipt_url  TEXT,
  created_by   UUID REFERENCES users(id) ON DELETE SET NULL,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_expenses_property_date ON expenses(property_id, spent_at);

-- ---------- complaints ----------
CREATE TABLE complaints (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  property_id  UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
  room_id      UUID REFERENCES rooms(id) ON DELETE SET NULL,
  tenant_id    UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
  title        VARCHAR(150) NOT NULL,
  description  TEXT,
  photo_url    TEXT,
  priority     priority_level NOT NULL DEFAULT 'medium',
  status       complaint_status NOT NULL DEFAULT 'open',
  resolved_at  TIMESTAMPTZ,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_complaints_property_status ON complaints(property_id, status);

-- ---------- notifications ----------
CREATE TABLE notifications (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title       VARCHAR(150) NOT NULL,
  body        TEXT,
  type        VARCHAR(40) NOT NULL,                  -- invoice_created, payment_verified, ...
  data        JSONB,                                 -- mis. {"invoice_id": "..."}
  is_read     BOOLEAN NOT NULL DEFAULT FALSE,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_notifications_user_unread ON notifications(user_id, is_read);

-- ---------- Trigger updated_at untuk tabel yang punya kolomnya ----------
DO $$
DECLARE t TEXT;
BEGIN
  FOREACH t IN ARRAY ARRAY['users','properties','rooms','tenants','contracts','invoices','complaints']
  LOOP
    EXECUTE format(
      'CREATE TRIGGER trg_%1$s_updated BEFORE UPDATE ON %1$s
       FOR EACH ROW EXECUTE FUNCTION set_updated_at()', t);
  END LOOP;
END $$;

-- ---------- Sinkronisasi status kamar dengan kontrak ----------
CREATE OR REPLACE FUNCTION sync_room_status() RETURNS trigger AS $$
BEGIN
  IF (TG_OP = 'INSERT' AND NEW.status = 'active') THEN
    UPDATE rooms SET status = 'occupied' WHERE id = NEW.room_id;
  ELSIF (TG_OP = 'UPDATE' AND OLD.status = 'active' AND NEW.status <> 'active') THEN
    UPDATE rooms SET status = 'available' WHERE id = NEW.room_id AND status = 'occupied';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_contracts_sync_room
AFTER INSERT OR UPDATE OF status ON contracts
FOR EACH ROW EXECUTE FUNCTION sync_room_status();

-- ---------- Hitung ulang total & status invoice ----------
CREATE OR REPLACE FUNCTION recalc_invoice(p_invoice UUID) RETURNS void AS $$
DECLARE
  v_total NUMERIC(12,2);
  v_paid  NUMERIC(12,2);
  v_due   DATE;
BEGIN
  SELECT COALESCE(SUM(amount), 0) INTO v_total FROM invoice_items WHERE invoice_id = p_invoice;
  SELECT COALESCE(SUM(amount), 0) INTO v_paid
    FROM payments WHERE invoice_id = p_invoice AND status = 'verified';
  SELECT due_date INTO v_due FROM invoices WHERE id = p_invoice;

  UPDATE invoices SET
    total_amount = v_total,
    paid_amount  = v_paid,
    status = CASE
      WHEN status = 'void'                 THEN 'void'
      WHEN v_total > 0 AND v_paid >= v_total THEN 'paid'
      WHEN v_paid > 0                      THEN 'partial'
      WHEN v_due < CURRENT_DATE            THEN 'overdue'
      ELSE 'unpaid'
    END::invoice_status
  WHERE id = p_invoice;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION trg_recalc_from_items() RETURNS trigger AS $$
BEGIN
  PERFORM recalc_invoice(COALESCE(NEW.invoice_id, OLD.invoice_id));
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_items_recalc
AFTER INSERT OR UPDATE OR DELETE ON invoice_items
FOR EACH ROW EXECUTE FUNCTION trg_recalc_from_items();

CREATE TRIGGER trg_payments_recalc
AFTER INSERT OR UPDATE OR DELETE ON payments
FOR EACH ROW EXECUTE FUNCTION trg_recalc_from_items();

-- ---------- Seed fasilitas umum ----------
INSERT INTO facilities (name) VALUES
  ('AC'), ('Kipas angin'), ('Kamar mandi dalam'), ('Kasur'), ('Lemari'),
  ('WiFi'), ('Parkir motor'), ('Dapur bersama'), ('Air panas')
ON CONFLICT DO NOTHING;
