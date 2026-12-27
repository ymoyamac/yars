mod layouts;
mod modules;
mod platform;
mod providers;
mod routes;
mod ui;

use dioxus::prelude::*;
use providers::DatabaseProvider;

#[component]
pub fn App() -> Element {
    rsx! {
        DatabaseProvider {
            h1 { "YaRs" }
        }
    }
}
