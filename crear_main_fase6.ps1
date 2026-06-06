$p = "C:\Users\KayZen\Downloads\notepad-app\src-tauri\src\main.rs"
$content = @'
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]
use tauri::Manager;
use ropey::Rope;
use std::sync::Mutex;
use regex::Regex;
use aho_corasick::AhoCorasick;
use memmap2::MmapOptions;
use moka::future::Cache;
use once_cell::sync::Lazy;
use std::fs::File;

// Umbral para usar memmap2: archivos mayores a 10MB
const LARGE_FILE_THRESHOLD: u64 = 10 * 1024 * 1024;

// Cache global de contenido de archivos (max 50MB total, TTL 5 minutos)
static FILE_CACHE: Lazy<Cache<String, String>> = Lazy::new(|| {
    Cache::builder()
        .max_capacity(50 * 1024 * 1024)
        .time_to_live(std::time::Duration::from_secs(300))
        .build()
});

struct EditorState {
    rope: Rope,
    file_path: Option<String>,
    is_modified: bool,
}

impl EditorState {
    fn new() -> Self {
        Self { rope: Rope::new(), file_path: None, is_modified: false }
    }
}

struct AppState(Mutex<EditorState>);

#[derive(serde::Serialize, serde::Deserialize, Debug)]
struct FileContent {
    content: String,
    file_path: String,
    file_name: String,
    file_size: u64,
    is_large: bool,
}

#[derive(serde::Serialize, serde::Deserialize, Debug)]
struct CommandResult { success: bool, message: String }

#[derive(serde::Serialize, serde::Deserialize, Debug, Clone)]
struct Preferences {
    color_bg: String,
    color_text: String,
    font_family: String,
    font_size: u32,
    opacity: f32,
}

impl Default for Preferences {
    fn default() -> Self {
        Self {
            color_bg: String::from("#1e1e1e"),
            color_text: String::from("#d4d4d4"),
            font_family: String::from("Consolas, monospace"),
            font_size: 14,
            opacity: 1.0,
        }
    }
}

#[derive(serde::Serialize, serde::Deserialize, Debug)]
struct SearchMatch { start: usize, end: usize, line: usize }

#[derive(serde::Serialize, serde::Deserialize, Debug)]
struct SearchResult { matches: Vec<SearchMatch>, total: usize }

#[derive(serde::Serialize, serde::Deserialize, Debug)]
struct ReplaceResult { new_content: String, replacements: usize }

// Lee un archivo usando memmap2 para archivos grandes o tokio para pequenos
async fn read_file_smart(path: &str) -> Result<(String, u64), String> {
    // Verificar cache primero
    if let Some(cached) = FILE_CACHE.get(path).await {
        let size = cached.len() as u64;
        return Ok((cached, size));
    }

    let metadata = tokio::fs::metadata(path).await.map_err(|e| e.to_string())?;
    let file_size = metadata.len();

    let content = if file_size > LARGE_FILE_THRESHOLD {
        // Archivo grande: usar memmap2 para lectura eficiente
        let file = File::open(path).map_err(|e| e.to_string())?;
        let mmap = unsafe { MmapOptions::new().map(&file).map_err(|e| e.to_string())? };
        String::from_utf8_lossy(&mmap).into_owned()
    } else {
        // Archivo normal: leer con tokio
        tokio::fs::read_to_string(path).await.map_err(|e| e.to_string())?
    };

    // Guardar en cache
    FILE_CACHE.insert(path.to_string(), content.clone()).await;

    Ok((content, file_size))
}

#[tauri::command]
async fn new_file(state: tauri::State<'_, AppState>) -> Result<CommandResult, String> {
    let mut editor = state.0.lock().map_err(|e| e.to_string())?;
    editor.rope = Rope::new();
    editor.file_path = None;
    editor.is_modified = false;
    Ok(CommandResult { success: true, message: String::from("Nuevo archivo") })
}

#[tauri::command]
async fn open_file(path: String, state: tauri::State<'_, AppState>) -> Result<FileContent, String> {
    let (content, file_size) = read_file_smart(&path).await?;
    let is_large = file_size > LARGE_FILE_THRESHOLD;
    let rope = Rope::from_str(&content);
    let file_name = std::path::Path::new(&path)
        .file_name()
        .and_then(|n| n.to_str())
        .unwrap_or("archivo")
        .to_string();
    {
        let mut editor = state.0.lock().map_err(|e| e.to_string())?;
        editor.rope = rope;
        editor.file_path = Some(path.clone());
        editor.is_modified = false;
    }
    Ok(FileContent { content, file_path: path, file_name, file_size, is_large })
}

#[tauri::command]
async fn save_file(content: String, state: tauri::State<'_, AppState>) -> Result<CommandResult, String> {
    let path = {
        let editor = state.0.lock().map_err(|e| e.to_string())?;
        editor.file_path.clone()
    };
    match path {
        Some(p) => {
            tokio::fs::write(&p, content.as_bytes()).await.map_err(|e| e.to_string())?;
            // Invalidar cache al guardar
            FILE_CACHE.invalidate(&p).await;
            let mut editor = state.0.lock().map_err(|e| e.to_string())?;
            editor.rope = Rope::from_str(&content);
            editor.is_modified = false;
            Ok(CommandResult { success: true, message: p })
        }
        None => Ok(CommandResult { success: false, message: String::from("sin_ruta") })
    }
}

#[tauri::command]
async fn save_file_as(path: String, content: String, state: tauri::State<'_, AppState>) -> Result<CommandResult, String> {
    tokio::fs::write(&path, content.as_bytes()).await.map_err(|e| e.to_string())?;
    FILE_CACHE.invalidate(&path).await;
    let mut editor = state.0.lock().map_err(|e| e.to_string())?;
    editor.rope = Rope::from_str(&content);
    editor.file_path = Some(path.clone());
    editor.is_modified = false;
    Ok(CommandResult { success: true, message: path })
}

#[tauri::command]
async fn update_buffer(content: String, state: tauri::State<'_, AppState>) -> Result<CommandResult, String> {
    let mut editor = state.0.lock().map_err(|e| e.to_string())?;
    editor.rope = Rope::from_str(&content);
    editor.is_modified = true;
    Ok(CommandResult { success: true, message: String::from("ok") })
}

#[tauri::command]
async fn get_preferences(app: tauri::AppHandle) -> Result<Preferences, String> {
    let store = tauri_plugin_store::StoreExt::store(&app, "preferences.json")
        .map_err(|e| e.to_string())?;
    let prefs = store.get("preferences")
        .and_then(|v| serde_json::from_value(v).ok())
        .unwrap_or_default();
    Ok(prefs)
}

#[tauri::command]
async fn set_preferences(app: tauri::AppHandle, preferences: Preferences) -> Result<CommandResult, String> {
    let store = tauri_plugin_store::StoreExt::store(&app, "preferences.json")
        .map_err(|e| e.to_string())?;
    let value = serde_json::to_value(&preferences).map_err(|e| e.to_string())?;
    store.set("preferences", value);
    store.save().map_err(|e| e.to_string())?;
    Ok(CommandResult { success: true, message: String::from("Preferencias guardadas") })
}

#[tauri::command]
async fn search_text(
    content: String,
    query: String,
    use_regex: bool,
    case_sensitive: bool,
) -> Result<SearchResult, String> {
    if query.is_empty() {
        return Ok(SearchResult { matches: vec![], total: 0 });
    }
    let mut matches: Vec<SearchMatch> = Vec::new();
    if use_regex {
        let pattern = if case_sensitive {
            Regex::new(&query).map_err(|e| e.to_string())?
        } else {
            Regex::new(&format!("(?i){}", query)).map_err(|e| e.to_string())?
        };
        for m in pattern.find_iter(&content) {
            let line = content[..m.start()].chars().filter(|&c| c == '\n').count() + 1;
            matches.push(SearchMatch { start: m.start(), end: m.end(), line });
        }
    } else {
        let search_content = if case_sensitive { content.clone() } else { content.to_lowercase() };
        let search_query = if case_sensitive { query.clone() } else { query.to_lowercase() };
        let ac = AhoCorasick::new([&search_query]).map_err(|e| e.to_string())?;
        for m in ac.find_iter(&search_content) {
            let line = content[..m.start()].chars().filter(|&c| c == '\n').count() + 1;
            matches.push(SearchMatch { start: m.start(), end: m.end(), line });
        }
    }
    let total = matches.len();
    Ok(SearchResult { matches, total })
}

#[tauri::command]
async fn replace_text(
    content: String,
    query: String,
    replacement: String,
    use_regex: bool,
    case_sensitive: bool,
    replace_all: bool,
) -> Result<ReplaceResult, String> {
    if query.is_empty() {
        return Ok(ReplaceResult { new_content: content, replacements: 0 });
    }
    let (new_content, replacements) = if use_regex {
        let pattern = if case_sensitive {
            Regex::new(&query).map_err(|e| e.to_string())?
        } else {
            Regex::new(&format!("(?i){}", query)).map_err(|e| e.to_string())?
        };
        if replace_all {
            let count = pattern.find_iter(&content).count();
            let result = pattern.replace_all(&content, replacement.as_str()).to_string();
            (result, count)
        } else {
            let count = if pattern.is_match(&content) { 1 } else { 0 };
            let result = pattern.replacen(&content, 1, replacement.as_str()).to_string();
            (result, count)
        }
    } else {
        let search_query = if case_sensitive { query.clone() } else { query.to_lowercase() };
        let search_content = if case_sensitive { content.clone() } else { content.to_lowercase() };
        if replace_all {
            let count = search_content.matches(&search_query as &str).count();
            let result = if case_sensitive {
                content.replace(&query as &str, &replacement)
            } else {
                let ac = AhoCorasick::new([&search_query]).map_err(|e| e.to_string())?;
                ac.replace_all(&content, &[replacement.as_str()])
            };
            (result, count)
        } else {
            if let Some(pos) = search_content.find(&search_query as &str) {
                let mut result = content.clone();
                result.replace_range(pos..pos + query.len(), &replacement);
                (result, 1)
            } else {
                (content, 0)
            }
        }
    };
    Ok(ReplaceResult { new_content, replacements })
}

fn main() {
    tauri::Builder::default()
        .plugin(tauri_plugin_dialog::init())
        .plugin(tauri_plugin_fs::init())
        .plugin(tauri_plugin_store::Builder::default().build())
        .manage(AppState(Mutex::new(EditorState::new())))
        .setup(|app| {
            if let Some(w) = app.get_webview_window("main") {
                let _ = w.set_title("Sin titulo - Bloc de Notas");
            }
            Ok(())
        })
        .invoke_handler(tauri::generate_handler![
            new_file, open_file, save_file, save_file_as,
            update_buffer, get_preferences, set_preferences,
            search_text, replace_text
        ])
        .run(tauri::generate_context!())
        .expect("Error al iniciar Tauri");
}
'@
[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "main.rs fase 6 OK"
Get-Content $p -TotalCount 3
