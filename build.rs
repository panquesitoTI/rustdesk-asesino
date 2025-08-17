use anyhow::Result;
use std::path::Path;
use std::process::Command;
use vcpkg;

fn check_vcpkg_libs() -> Result<()> {
    println!("cargo:rerun-if-env-changed=VCPKG_ROOT");
    
    let required_libs = ["opus", "vpx", "yuv"];
    for lib in required_libs {
        if let Err(e) = vcpkg::find_package(lib) {
            eprintln!("❌ Error con {}: {}", lib, e);
            eprintln!("💉 Ejecuta: vcpkg install {}:x64-windows-static", lib);
            std::process::exit(1);
        }
    }
    Ok(())
}

#[cfg(windows)]
fn build_windows() -> Result<()> {
    let files = [
        "src/platform/windows.cc",
        "src/platform/windows_delete_test_cert.cc"
    ];
    
    for file in &files {
        if !Path::new(file).exists() {
            eprintln!("⚠️ Archivo {} no encontrado - compilación continuará sin él", file);
            continue;
        }
        
        cc::Build::new()
            .file(file)
            .cpp(true)
            .compile(&format!("windows_{}", file.replace('/', "_")));
        
        println!("cargo:rerun-if-changed={}", file);
    }

    println!("cargo:rustc-link-lib=WtsApi32");
    Ok(())
}

fn gen_version() -> String {
    match Command::new("git")
        .args(["describe", "--always", "--tags", "--dirty=-modified"])
        .output()
    {
        Ok(output) if output.status.success() => {
            String::from_utf8_lossy(&output.stdout).trim().to_string()
        },
        _ => String::from("1.0.0-custom")
    }
}

fn main() -> Result<()> {
    // Verificación de dependencias primero
    check_vcpkg_libs()?;

    // Configuración de versión
    println!("cargo:rustc-env=VERSION={}", gen_version());
    println!("cargo:rerun-if-changed=.git/HEAD");
    println!("cargo:rerun-if-changed=build.rs");

    // Compilación condicional
    #[cfg(windows)]
    build_windows()?;
    
    Ok(())
}
