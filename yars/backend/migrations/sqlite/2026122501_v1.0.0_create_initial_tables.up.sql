-- ===== MOCA: users =====

CREATE TABLE t_moca_users (
    id TEXT NOT NULL PRIMARY KEY,
    name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    second_last_name TEXT,
    birth_date TEXT CHECK (birth_date IS strftime('%Y-%m-%d %H:%M:%f', birth_date)),
    phone TEXT,

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

-- ===== DCL: general domain catalogs =====

CREATE TABLE t_dcl_cat_countries (
    id TEXT NOT NULL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    iso_code TEXT NOT NULL UNIQUE,

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

CREATE TABLE t_dcl_cat_states (
    id TEXT NOT NULL PRIMARY KEY,
    country_id TEXT NOT NULL REFERENCES t_dcl_cat_countries (id),
    name TEXT NOT NULL,
    code TEXT NOT NULL,

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    UNIQUE (country_id, code),
    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

CREATE TABLE t_dcl_cat_localities (
    id TEXT NOT NULL PRIMARY KEY,
    state_id TEXT NOT NULL REFERENCES t_dcl_cat_states (id),
    name TEXT NOT NULL,
    code TEXT NOT NULL,

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    UNIQUE (state_id, code),
    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

-- ===== MOCA: credentials and addresses =====

CREATE TABLE t_moca_users_accounts (
    id TEXT NOT NULL PRIMARY KEY,
    user_id TEXT NOT NULL UNIQUE REFERENCES t_moca_users (id),
    email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    last_login_at TEXT CHECK (last_login_at IS strftime('%Y-%m-%d %H:%M:%f', last_login_at)),
    failed_login_attempts INTEGER NOT NULL DEFAULT 0 CHECK (failed_login_attempts BETWEEN 0 AND 99),
    locked_until TEXT CHECK (locked_until IS strftime('%Y-%m-%d %H:%M:%f', locked_until)),

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

CREATE TABLE t_moca_users_addresses (
    id TEXT NOT NULL PRIMARY KEY,
    country_id TEXT NOT NULL REFERENCES t_dcl_cat_countries (id),
    state_id TEXT REFERENCES t_dcl_cat_states (id),
    locality_id TEXT REFERENCES t_dcl_cat_localities (id),
    region_name TEXT,
    city_name TEXT,
    neighborhood TEXT NOT NULL,
    street TEXT NOT NULL,
    exterior_number TEXT NOT NULL,
    interior_number TEXT,
    postal_code TEXT NOT NULL,

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

CREATE TABLE t_moca_users_addresses_hub (
    id TEXT NOT NULL PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES t_moca_users (id),
    address_id TEXT NOT NULL REFERENCES t_moca_users_addresses (id),
    is_primary INTEGER NOT NULL DEFAULT 0 CHECK (is_primary IN (0, 1)),

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    UNIQUE (user_id, address_id),
    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

-- BR-010: one primary address per user
CREATE UNIQUE INDEX ux_moca_users_addresses_hub_primary
    ON t_moca_users_addresses_hub (user_id)
    WHERE is_primary = 1 AND is_active = 1;

-- ===== FMT: accounts, jars, contributions and balance history =====

CREATE TABLE t_fmt_financial_institutions (
    id TEXT NOT NULL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    description TEXT,

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

CREATE TABLE t_fmt_cat_currencies (
    id TEXT NOT NULL PRIMARY KEY,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    symbol TEXT NOT NULL,

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

CREATE TABLE t_fmt_cat_contribution_types (
    id TEXT NOT NULL PRIMARY KEY,
    code TEXT NOT NULL UNIQUE,
    description TEXT NOT NULL,

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

CREATE TABLE t_fmt_bank_accounts (
    id TEXT NOT NULL PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES t_moca_users (id),
    financial_institution_id TEXT NOT NULL REFERENCES t_fmt_financial_institutions (id),
    currency_id TEXT NOT NULL REFERENCES t_fmt_cat_currencies (id),
    name TEXT NOT NULL,
    description TEXT,
    registered_at TEXT NOT NULL CHECK (registered_at IS strftime('%Y-%m-%d %H:%M:%f', registered_at)),

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

-- BR-012: unique name among the active accounts of a user
CREATE UNIQUE INDEX ux_fmt_bank_accounts_user_name
    ON t_fmt_bank_accounts (user_id, name)
    WHERE is_active = 1;

CREATE TABLE t_fmt_jars (
    id TEXT NOT NULL PRIMARY KEY,
    bank_account_id TEXT NOT NULL REFERENCES t_fmt_bank_accounts (id),
    name TEXT NOT NULL,
    description TEXT,
    icon TEXT NOT NULL,
    color TEXT NOT NULL,

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

-- BR-018: unique name among the active jars of an account
CREATE UNIQUE INDEX ux_fmt_jars_account_name
    ON t_fmt_jars (bank_account_id, name)
    WHERE is_active = 1;

CREATE TABLE t_fmt_contributions (
    id TEXT NOT NULL PRIMARY KEY,
    bank_account_id TEXT NOT NULL REFERENCES t_fmt_bank_accounts (id),
    contribution_type_id TEXT NOT NULL REFERENCES t_fmt_cat_contribution_types (id),
    amount REAL NOT NULL CHECK (amount > 0),
    contributed_at TEXT NOT NULL CHECK (contributed_at IS strftime('%Y-%m-%d %H:%M:%f', contributed_at)),
    note TEXT,

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

CREATE INDEX ix_fmt_contributions_account_date
    ON t_fmt_contributions (bank_account_id, contributed_at);

CREATE TABLE t_fmt_allocations (
    id TEXT NOT NULL PRIMARY KEY,
    contribution_id TEXT NOT NULL REFERENCES t_fmt_contributions (id),
    jar_id TEXT NOT NULL REFERENCES t_fmt_jars (id),
    amount REAL NOT NULL CHECK (amount > 0),

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    UNIQUE (contribution_id, jar_id),
    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

CREATE INDEX ix_fmt_allocations_jar ON t_fmt_allocations (jar_id);

CREATE TABLE t_fmt_total_balances (
    id TEXT NOT NULL PRIMARY KEY,
    bank_account_id TEXT NOT NULL REFERENCES t_fmt_bank_accounts (id),
    contribution_id TEXT NOT NULL REFERENCES t_fmt_contributions (id),
    previous_balance REAL NOT NULL CHECK (previous_balance >= 0),
    change_amount REAL NOT NULL CHECK (change_amount <> 0),
    new_balance REAL NOT NULL CHECK (new_balance >= 0),

    -- Audit
    created_at TEXT NOT NULL CHECK (created_at IS strftime('%Y-%m-%d %H:%M:%f', created_at)),
    updated_at TEXT NOT NULL CHECK (updated_at IS strftime('%Y-%m-%d %H:%M:%f', updated_at)),
    created_by TEXT NOT NULL REFERENCES t_moca_users (id),
    updated_by TEXT NOT NULL REFERENCES t_moca_users (id),
    is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    deactivated_at TEXT CHECK (deactivated_at IS strftime('%Y-%m-%d %H:%M:%f', deactivated_at)),
    version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),

    -- Half a cent of tolerance, because amounts are f64
    CHECK (abs(previous_balance + change_amount - new_balance) < 0.005),
    CHECK (updated_at >= created_at),
    CHECK ((is_active = 1) = (deactivated_at IS NULL))
) STRICT;

CREATE INDEX ix_fmt_total_balances_account_date
    ON t_fmt_total_balances (bank_account_id, created_at);
