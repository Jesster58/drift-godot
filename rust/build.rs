fn main() {
    let dir = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../godot/bin");
    println!("cargo:rustc-link-search=native={}", dir.display());
    println!("cargo:rustc-link-lib=dylib=patterns");
    println!("cargo:rustc-link-arg=-Wl,-rpath,$ORIGIN");
    if std::env::var("PROFILE").as_deref() == Ok("debug") {
        println!("cargo:rustc-link-arg=-Wl,-rpath,{}", dir.display());
    }
    println!("cargo:rerun-if-changed=../godot/bin/libpatterns.so");
}
