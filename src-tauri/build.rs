// build.rs es requerido por Tauri para generar el código de integración
// entre el backend Rust y el frontend. No modificar su contenido salvo
// que Tauri lo requiera explícitamente en versiones futuras.
fn main() {
    tauri_build::build()
}