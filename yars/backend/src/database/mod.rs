mod database_err;
mod sqlite;

pub use database_err::DatabaseErr;
pub use sqlite::{SqliteConfig, SqliteDatabase};

use sqlx::Pool;

pub trait Database: Sized + Send + Sync {
    type Driver: sqlx::Database;

    type Config: Send;

    fn connect(config: Self::Config) -> impl Future<Output = Result<Self, DatabaseErr>> + Send;

    fn migrate(&self) -> impl Future<Output = Result<(), DatabaseErr>> + Send;

    fn pool(&self) -> &Pool<Self::Driver>;

    fn open(config: Self::Config) -> impl Future<Output = Result<Self, DatabaseErr>> + Send {
        async {
            let database = Self::connect(config).await?;
            database.migrate().await?;
            Ok(database)
        }
    }
}
