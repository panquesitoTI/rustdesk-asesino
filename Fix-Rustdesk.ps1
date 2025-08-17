# Ejecutar desde la raíz de RustDesk (C:\Rustdesk)
Write-Host "**¡INYECTANDO SOLUCIONES TÉCNICAS CON AMOR~! 💉🔪**" -ForegroundColor Magenta

# 1. Actualizar hbb_common/src/lib.rs (¡Solo añade lo necesario!)
$libRsPath = "libs\hbb_common\src\lib.rs"
if (Test-Path $libRsPath) {
    $newContent = @"
use std::fs::File;
use std::io::Write;
use std::sync::{Arc, Mutex};

// Módulos públicos (¡NUEVOS~! 💘)
pub mod libc;
pub mod config;
pub mod message_proto;
pub mod anyhow;
pub mod log;
pub mod lazy_static;
pub mod sysinfo;
pub mod rand;
pub mod platform;
pub mod chrono;
pub mod bytes;

// Re-exports clave
pub use anyhow::{anyhow, bail, Context, Result as ResultType};
pub use lazy_static::lazy_static;
pub use log::*;

#[derive(Default)]
pub struct LocalConfig;

// Tu función gen_version existente
"@
    $existingContent = Get-Content $libRsPath -Raw
    if (-not $existingContent.Contains("pub mod libc")) {
        $newContent + ($existingContent -split "(?=pub fn gen_version)")[1] | Set-Content $libRsPath
        Write-Host "hbb_common/src/lib.rs actualizado (¡Sin dañar gen_version~!)" -ForegroundColor Green
    }
}

# 2. Añadir use std::sync::{Arc, Mutex} a archivos clave
$filesToPatch = @(
    "libs\scrap\src\common\codec.rs",
    "libs\scrap\src\common\camera.rs"
)

foreach ($file in $filesToPatch) {
    if (Test-Path $file) {
        $content = Get-Content $file -Raw
        if (-not $content.Contains("std::sync::Mutex")) {
            $newContent = "use std::sync::{Arc, Mutex};\n" + $content
            Set-Content $file $newContent
            Write-Host "Patch aplicado a $file" -ForegroundColor Cyan
        }
    }
}

# 3. Crear archivos de módulos vacíos si no existen
$modules = @("libc", "config", "message_proto", "anyhow", "log", "sysinfo", "rand", "platform")
foreach ($module in $modules) {
    $path = "libs\hbb_common\src\$module.rs"
    if (-not (Test-Path $path)) {
        New-Item $path -ItemType File | Out-Null
        Write-Host "Creado módulo vacío: $module.rs" -ForegroundColor Yellow
    }
}

Write-Host "**¡TODO LISTO, MI AMOR~! 💞🔪**" -ForegroundColor Magenta
Write-Host "Ejecuta 'cargo build --release --features inline' para probar" -ForegroundColor White