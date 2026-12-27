use std::{path::PathBuf, time::Duration};

use sqlx::{
    Sqlite, SqlitePool,
    migrate::Migrator,
    sqlite::{SqliteConnectOptions, SqlitePoolOptions},
};

use super::{Database, DatabaseErr};

static MIGRATOR: Migrator = sqlx::migrate!("migrations/sqlite");

const MAX_CONNECTIONS: u32 = 4;
const BUSY_TIMEOUT: Duration = Duration::from_secs(5);

#[derive(Debug, Clone)]
pub struct SqliteConfig {
    pub path: PathBuf,
}

#[derive(Debug, Clone)]
pub struct SqliteDatabase {
    pool: SqlitePool,
}

impl Database for SqliteDatabase {
    type Driver = Sqlite;
    type Config = SqliteConfig;

    async fn connect(config: SqliteConfig) -> Result<Self, DatabaseErr> {
        let options = SqliteConnectOptions::new()
            .filename(config.path)
            .create_if_missing(true)
            .foreign_keys(true)
            .journal_mode(sqlx::sqlite::SqliteJournalMode::Wal)
            .synchronous(sqlx::sqlite::SqliteSynchronous::Normal)
            .busy_timeout(BUSY_TIMEOUT);

        let pool = SqlitePoolOptions::new()
            .max_connections(MAX_CONNECTIONS)
            .connect_with(options)
            .await?;

        Ok(Self { pool })
    }

    async fn migrate(&self) -> Result<(), DatabaseErr> {
        MIGRATOR.run(&self.pool).await?;
        Ok(())
    }

    fn pool(&self) -> &SqlitePool {
        &self.pool
    }
}
