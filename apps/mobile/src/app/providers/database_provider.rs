use dioxus::prelude::*;
use tracing::error;
use yars_backend::database::{Database, SqliteConfig, SqliteDatabase};

use crate::app::platform::storage::database_path;

#[component]
pub fn DatabaseProvider(children: Element) -> Element {
    let database = use_resource(open_database);

    match &*database.read() {
        None => rsx! {
            p { "Loading data..." }
        },
        Some(Err(())) => rsx! {
            p { "We couldn't open your data. Close the app and try again." }
        },
        Some(Ok(database)) => {
            provide_context(database.clone());
            children
        }
    }
}

async fn open_database() -> Result<SqliteDatabase, ()> {
    let Some(path) = database_path() else {
        error!("could not get the data directory of the app");
        return Err(());
    };

    SqliteDatabase::open(SqliteConfig { path })
        .await
        .map_err(|err| error!(?err, "could not open the database"))
}
