use std::{env, path::PathBuf};

use sqlx::{SqlitePool, sqlite::SqliteQueryResult};
use time::OffsetDateTime;
use uuid::Uuid;
use yars_backend::database::{Database, SqliteConfig, SqliteDatabase};

const NOW: &str = "2026-12-26 01:02:03.004";
const LATER: &str = "2026-12-26 02:00:00.000";

const INSERT_USER: &str = "INSERT INTO t_moca_users \
    (id, name, last_name, created_at, updated_at, created_by, updated_by, is_active, deactivated_at) \
    VALUES (?1, 'Ana', 'Ruiz', ?2, ?2, ?3, ?3, ?4, ?5)";

const INSERT_COUNTRY: &str = "INSERT INTO t_dcl_cat_countries \
    (id, name, iso_code, created_at, updated_at, created_by, updated_by) \
    VALUES (?1, 'México', 'MX', ?2, ?2, ?3, ?3)";

fn temp_path() -> PathBuf {
    env::temp_dir().join(format!("yars-test-{}.db", Uuid::now_v7()))
}

async fn open(path: PathBuf) -> SqlitePool {
    let database = SqliteDatabase::open(SqliteConfig { path }).await.unwrap();
    database.pool().clone()
}

async fn database() -> SqlitePool {
    open(temp_path()).await
}

fn new_id() -> String {
    Uuid::now_v7().to_string()
}

async fn insert_user(
    pool: &SqlitePool,
    id: &str,
    created_by: &str,
    is_active: bool,
    deactivated_at: Option<&str>,
) -> sqlx::Result<SqliteQueryResult> {
    sqlx::query(INSERT_USER)
        .bind(id)
        .bind(NOW)
        .bind(created_by)
        .bind(is_active)
        .bind(deactivated_at)
        .execute(pool)
        .await
}

fn is_check_violation(result: sqlx::Result<SqliteQueryResult>) -> bool {
    matches!(result, Err(sqlx::Error::Database(err)) if err.is_check_violation())
}

fn is_foreign_key_violation(result: sqlx::Result<SqliteQueryResult>) -> bool {
    matches!(result, Err(sqlx::Error::Database(err)) if err.is_foreign_key_violation())
}

#[tokio::test]
async fn open_creates_the_tables_of_every_module() {
    let pool = database().await;

    let tables: Vec<(String, i64)> = sqlx::query_as(
        "SELECT substr(name, 1, 6), count(*) FROM sqlite_schema \
         WHERE type = 'table' AND name LIKE 't\\_%' ESCAPE '\\' GROUP BY 1 ORDER BY 1",
    )
    .fetch_all(&pool)
    .await
    .unwrap();

    let expected = [("t_dcl_", 3), ("t_fmt_", 8), ("t_moca", 4)];
    assert_eq!(
        tables,
        expected.map(|(name, count)| (name.to_owned(), count))
    );
}

#[tokio::test]
async fn open_accepts_an_existing_database() {
    let path = temp_path();
    let id = new_id();

    let pool = open(path.clone()).await;
    insert_user(&pool, &id, &id, true, None).await.unwrap();
    pool.close().await;

    let pool = open(path).await;
    let users: i64 = sqlx::query_scalar("SELECT count(*) FROM t_moca_users")
        .fetch_one(&pool)
        .await
        .unwrap();
    assert_eq!(users, 1);
}

#[tokio::test]
async fn a_user_can_be_its_own_creator() {
    let pool = database().await;
    let id = new_id();

    assert!(insert_user(&pool, &id, &id, true, None).await.is_ok());
}

#[tokio::test]
async fn foreign_keys_work_between_modules() {
    let pool = database().await;

    let result = sqlx::query(INSERT_COUNTRY)
        .bind(new_id())
        .bind(NOW)
        .bind(new_id())
        .execute(&pool)
        .await;

    assert!(is_foreign_key_violation(result));
}

#[tokio::test]
async fn deactivation_must_be_consistent() {
    let pool = database().await;
    let id = new_id();

    assert!(is_check_violation(
        insert_user(&pool, &id, &id, true, Some(LATER)).await
    ));
    assert!(is_check_violation(
        insert_user(&pool, &id, &id, false, None).await
    ));
    assert!(
        insert_user(&pool, &id, &id, false, Some(LATER))
            .await
            .is_ok()
    );
}

#[tokio::test]
async fn dates_must_use_the_documented_format() {
    let pool = database().await;
    let id = new_id();

    // sqlx writes `OffsetDateTime` as RFC 3339 by default.
    let result = sqlx::query(INSERT_USER)
        .bind(&id)
        .bind(OffsetDateTime::now_utc())
        .bind(&id)
        .bind(true)
        .bind(None::<&str>)
        .execute(&pool)
        .await;

    assert!(is_check_violation(result));
}

#[tokio::test]
async fn ids_must_be_text() {
    let pool = database().await;
    let id = Uuid::now_v7();

    // sqlx writes `Uuid` as BLOB by default, and STRICT tables reject it.
    let result = sqlx::query(INSERT_USER)
        .bind(id)
        .bind(NOW)
        .bind(id)
        .bind(true)
        .bind(None::<&str>)
        .execute(&pool)
        .await;
    assert!(result.is_err());

    let id = id.hyphenated();
    let result = sqlx::query(INSERT_USER)
        .bind(id)
        .bind(NOW)
        .bind(id)
        .bind(true)
        .bind(None::<&str>)
        .execute(&pool)
        .await;
    assert!(result.is_ok());
}
