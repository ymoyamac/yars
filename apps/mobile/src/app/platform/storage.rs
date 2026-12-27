use std::path::PathBuf;

const DATABASE_FILE: &str = "yars.db";
pub fn database_path() -> Option<PathBuf> {
    data_dir().map(|dir| dir.join(DATABASE_FILE))
}

#[cfg(target_os = "android")]
fn data_dir() -> Option<PathBuf> {
    use dioxus::prelude::manganis::{android::activity::with_activity, jni::objects::JString};

    with_activity(|env, activity| {
        let dir = env
            .call_method(activity, "getFilesDir", "()Ljava/io/File;", &[])
            .ok()?
            .l()
            .ok()?;
        let path = env
            .call_method(&dir, "getAbsolutePath", "()Ljava/lang/String;", &[])
            .ok()?
            .l()
            .ok()?;
        let path = JString::from(path);
        let path: String = env.get_string(&path).ok()?.into();

        Some(PathBuf::from(path))
    })
}

#[cfg(not(target_os = "android"))]
fn data_dir() -> Option<PathBuf> {
    std::env::current_dir().ok()
}
