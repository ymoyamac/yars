fn main() {
    // `migrate!` embeds the SQL files at compile time. Without this line, Cargo does not
    // recompile the crate when a migration is added.
    println!("cargo:rerun-if-changed=migrations");
}
