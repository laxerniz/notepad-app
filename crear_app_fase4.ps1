$p = "C:\Users\KayZen\Downloads\notepad-app\src\App.tsx"
$content = @"
import { createSignal, onMount, Show } from "solid-js";
import Editor, { editorState, setEditorState, setEditorContent } from "./components/Editor";
import SettingsPanel from "./components/SettingsPanel";
import SearchPanel from "./components/SearchPanel";
import { invoke } from "@tauri-apps/api/core";
import {
  openFileDialog,
  saveFileDialog,
  cmdNewFile,
  cmdOpenFile,
  cmdSaveFile,
  cmdSaveFileAs,
} from "./lib/tauri";

interface Preferences {
  color_bg: string;
  color_text: string;
  font_family: string;
  font_size: number;
  opacity: number;
}

function applyPreferences(prefs: Preferences): void {
  const root = document.documentElement;
  root.style.setProperty("--color-bg", prefs.color_bg);
  root.style.setProperty("--color-text", prefs.color_text);
  root.style.setProperty("--color-scrollbar-track", prefs.color_bg);
  root.style.setProperty("--font-family", prefs.font_family);
  root.style.setProperty("--font-size", prefs.font_size + "px");
  root.style.setProperty("--window-opacity", prefs.opacity.toString());
}

async function handleNuevo(): Promise<void> {
  if (editorState().isModified) {
    const ok = window.confirm("Hay cambios sin guardar. Crear nuevo archivo de todas formas?");
    if (!ok) return;
  }
  await cmdNewFile();
  setEditorContent("", null, "Sin titulo");
}

async function handleAbrir(): Promise<void> {
  if (editorState().isModified) {
    const ok = window.confirm("Hay cambios sin guardar. Abrir otro archivo de todas formas?");
    if (!ok) return;
  }
  const path = await openFileDialog();
  if (!path) return;
  const file = await cmdOpenFile(path);
  setEditorContent(file.content, file.file_path, file.file_name);
}

async function handleGuardar(): Promise<void> {
  const state = editorState();
  if (!state.filePath) {
    await handleGuardarComo();
    return;
  }
  const result = await cmdSaveFile(state.content);
  if (result.success) {
    setEditorState((prev) => ({ ...prev, isModified: false }));
  }
}

async function handleGuardarComo(): Promise<void> {
  const state = editorState();
  const path = await saveFileDialog(state.fileName);
  if (!path) return;
  const result = await cmdSaveFileAs(path, state.content);
  if (result.success) {
    const fileName = path.split("\\").pop() ?? path.split("/").pop() ?? "archivo";
    setEditorState((prev) => ({ ...prev, filePath: path, fileName, isModified: false }));
  }
}

function MenuBar(props: { onOpenSettings: () => void; onOpenSearch: () => void; onOpenReplace: () => void }) {
  const [openMenu, setOpenMenu] = createSignal<string | null>(null);
  function toggle(name: string): void { setOpenMenu((p) => (p === name ? null : name)); }
  function close(): void { setOpenMenu(null); }

  return (
    <nav class="menubar" aria-label="Barra de menu">
      <div class="menubar__item" onClick={() => toggle("archivo")} aria-haspopup="true">
        Archivo
        {openMenu() === "archivo" && (
          <ul class="menubar__dropdown" role="menu" onMouseLeave={close}>
            <li role="menuitem" onClick={() => { close(); void handleNuevo(); }}>
              Nuevo <span class="menubar__shortcut">Ctrl+N</span>
            </li>
            <li role="menuitem" onClick={() => { close(); void handleAbrir(); }}>
              Abrir... <span class="menubar__shortcut">Ctrl+O</span>
            </li>
            <li class="menubar__separator" role="separator" />
            <li role="menuitem" onClick={() => { close(); void handleGuardar(); }}>
              Guardar <span class="menubar__shortcut">Ctrl+S</span>
            </li>
            <li role="menuitem" onClick={() => { close(); void handleGuardarComo(); }}>
              Guardar como... <span class="menubar__shortcut">Ctrl+Shift+S</span>
            </li>
          </ul>
        )}
      </div>

      <div class="menubar__item" onClick={() => toggle("editar")} aria-haspopup="true">
        Editar
        {openMenu() === "editar" && (
          <ul class="menubar__dropdown" role="menu" onMouseLeave={close}>
            <li role="menuitem" onClick={() => { close(); document.execCommand("undo"); }}>
              Deshacer <span class="menubar__shortcut">Ctrl+Z</span>
            </li>
            <li role="menuitem" onClick={() => { close(); document.execCommand("redo"); }}>
              Rehacer <span class="menubar__shortcut">Ctrl+Y</span>
            </li>
            <li class="menubar__separator" role="separator" />
            <li role="menuitem" onClick={() => { close(); props.onOpenSearch(); }}>
              Buscar <span class="menubar__shortcut">Ctrl+F</span>
            </li>
            <li role="menuitem" onClick={() => { close(); props.onOpenReplace(); }}>
              Reemplazar <span class="menubar__shortcut">Ctrl+H</span>
            </li>
          </ul>
        )}
      </div>

      <div class="menubar__item" onClick={() => toggle("ver")} aria-haspopup="true">
        Ver
        {openMenu() === "ver" && (
          <ul class="menubar__dropdown" role="menu" onMouseLeave={close}>
            <li role="menuitem" onClick={() => { close(); props.onOpenSettings(); }}>
              Personalizacion visual
            </li>
          </ul>
        )}
      </div>

      <div class="menubar__title">
        {editorState().fileName}{editorState().isModified ? " •" : ""}
      </div>
    </nav>
  );
}

function StatusBar() {
  return (
    <footer class="statusbar" aria-label="Barra de estado">
      <div class="statusbar__section">
        <span>Ln {editorState().cursorLine}, Col {editorState().cursorCol}</span>
        <span>{editorState().totalLines} lineas</span>
      </div>
      <div class="statusbar__section">
        <span>{editorState().totalChars} caracteres</span>
        <span>UTF-8</span>
      </div>
    </footer>
  );
}

export default function App() {
  const [showSettings, setShowSettings] = createSignal(false);
  const [showSearch, setShowSearch] = createSignal(false);
  const [searchMode, setSearchMode] = createSignal<"search" | "replace">("search");

  onMount(async () => {
    try {
      const prefs = await invoke<Preferences>("get_preferences");
      applyPreferences(prefs);
    } catch (e) {
      console.error("Error cargando preferencias:", e);
    }
  });

  function openSearch(): void {
    setSearchMode("search");
    setShowSearch(true);
  }

  function openReplace(): void {
    setSearchMode("replace");
    setShowSearch(true);
  }

  function handleContentChange(newContent: string): void {
    setEditorState((prev) => ({ ...prev, content: newContent, isModified: true }));
    const textarea = document.querySelector(".editor-textarea") as HTMLTextAreaElement | null;
    if (textarea) {
      textarea.value = newContent;
    }
  }

  const handleKeyDown = async (e: KeyboardEvent): Promise<void> => {
    if (e.ctrlKey && e.key === "n") { e.preventDefault(); await handleNuevo(); }
    else if (e.ctrlKey && e.key === "o") { e.preventDefault(); await handleAbrir(); }
    else if (e.ctrlKey && e.shiftKey && e.key === "S") { e.preventDefault(); await handleGuardarComo(); }
    else if (e.ctrlKey && e.key === "s") { e.preventDefault(); await handleGuardar(); }
    else if (e.ctrlKey && e.key === "f") { e.preventDefault(); openSearch(); }
    else if (e.ctrlKey && e.key === "h") { e.preventDefault(); openReplace(); }
    else if (e.key === "Escape") { setShowSearch(false); }
  };

  return (
    <div onKeyDown={handleKeyDown} style={{ display: "contents" }}>
      <MenuBar
        onOpenSettings={() => setShowSettings(true)}
        onOpenSearch={openSearch}
        onOpenReplace={openReplace}
      />
      <Editor />
      <StatusBar />
      <Show when={showSearch()}>
        <SearchPanel
          mode={searchMode()}
          onClose={() => setShowSearch(false)}
          getContent={() => editorState().content}
          onContentChange={handleContentChange}
        />
      </Show>
      <Show when={showSettings()}>
        <SettingsPanel onClose={() => setShowSettings(false)} />
      </Show>
    </div>
  );
}
"@
[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "App.tsx fase 4 OK"
Get-Content $p -TotalCount 2
