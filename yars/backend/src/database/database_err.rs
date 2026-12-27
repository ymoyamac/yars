use sqlx::migrate::MigrateError;
use thiserror::Error;

#[derive(Debug, Error)]
pub enum DatabaseErr {
    #[error("could not open database")]
    Connection(#[from] sqlx::Error),
    #[error("could not apply the migration")]
    Migration(#[from] MigrateError),
}
