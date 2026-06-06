$p = "C:\Users\KayZen\Downloads\notepad-app\src-tauri\src\main.rs"
$content = @"
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]
use tauri::Manager;
use ropey::Rope;
use std::sync::Mutex;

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
struct FileContent { content: String, file_path: String, file_name: String }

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
    let content = tokio::fs::read_to_string(&path).await.map_err(|e| e.to_string())?;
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
    Ok(FileContent { content, file_path: path, file_name })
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
            update_buffer, get_preferences, set_preferences
        ])
        .run(tauri::generate_context!())
        .expect("Error al iniciar Tauri");
}
"@
[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "main.rs fase 3 OK"
Get-Content $p -TotalCount 2
