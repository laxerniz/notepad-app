import { createSignal, onMount, Show, For } from "solid-js";
import Editor, { editorState, setEditorState, setEditorContent, setEditorLoading, getColorRanges, setActiveColor, getActiveColor } from "./components/Editor";
import SettingsPanel, { applyPreferences } from "./components/SettingsPanel";
import SearchPanel from "./components/SearchPanel";
import ColorPicker from "./components/ColorPicker";
import { invoke } from "@tauri-apps/api/core";
import {
  openFileDialog, saveFileDialog,
  cmdNewFile, cmdOpenFile, cmdSaveFile, cmdSaveFileAs,
  cmdLoadColors, cmdSaveColors,
} from "./lib/tauri";

interface Preferences {
  color_bg: string;
  color_text: string;
  font_family: string;
  font_size: number;
  opacity: number;
  bg_alpha: number;
  theme: string;
  show_line_numbers: boolean;
}

async function handleNuevo(): Promise<void> {
  if (editorState().isModified) {
    const ok = window.confirm("Hay cambios sin guardar. Crear nuevo archivo?");
    if (!ok) return;
  }
  await cmdNewFile();
  setEditorContent("", null, "Sin titulo", 0, []);
}

async function handleAbrir(): Promise<void> {
  if (editorState().isModified) {
    const ok = window.confirm("Hay cambios sin guardar. Abrir otro archivo?");
    if (!ok) return;
  }
  const path = await openFileDialog();
  if (!path) return;
  setEditorLoading(true);
  const file = await cmdOpenFile(path);
  const ranges = await cmdLoadColors(file.file_path).catch(() => []);
  setEditorContent(file.content, file.file_path, file.file_name, file.file_size, ranges);
}

async function handleGuardar(): Promise<void> {
  const state = editorState();
  if (!state.filePath) { await handleGuardarComo(); return; }
  const result = await cmdSaveFile(state.content);
  if (result.success) {
    await cmdSaveColors(state.filePath, getColorRanges());
    setEditorState((prev) => ({ ...prev, isModified: false }));
  }
}

async function handleGuardarComo(): Promise<void> {
  const state = editorState();
  const path = await saveFileDialog(state.fileName);
  if (!path) return;
  const result = await cmdSaveFileAs(path, state.content);
  if (result.success) {
    await cmdSaveColors(path, getColorRanges());
    const fileName = path.split("\\").pop() ?? path.split("/").pop() ?? "archivo";
    setEditorState((prev) => ({ ...prev, filePath: path, fileName, isModified: false }));
  }
}

// Gutter de numeracion de lineas
function LineGutter() {
  const lines = () => {
    const count = editorState().totalLines;
    return Array.from({ length: count }, (_, i) => i + 1);
  };
  return (
    <div class="editor-gutter" aria-hidden="true">
      <For each={lines()}>
        {(n) => (
          <div class={"editor-gutter__line" + (n === editorState().cursorLine ? " editor-gutter__line--active" : "")}>
            {n}
          </div>
        )}
      </For>
    </div>
  );
}

function MenuBar(props: {
  onOpenSettings: () => void;
  onOpenSearch: () => void;
  onOpenReplace: () => void;
  activeColor: string;
  onColorChange: (c: string) => void;
}) {
  const [openMenu, setOpenMenu] = createSignal<string | null>(null);
  function toggle(name: string): void { setOpenMenu((p) => (p === name ? null : name)); }
  function close(): void { setOpenMenu(null); }
  return (
    <nav class="menubar" aria-label="Barra de menu">
      <div class="menubar__item" onClick={() => toggle("archivo")} aria-haspopup="true">
        Archivo
        {openMenu() === "archivo" && (
          <ul class="menubar__dropdown" role="menu" onMouseLeave={close}>
            <li role="menuitem" onClick={() => { close(); void handleNuevo(); }}>Nuevo <span class="menubar__shortcut">Ctrl+N</span></li>
            <li role="menuitem" onClick={() => { close(); void handleAbrir(); }}>Abrir... <span class="menubar__shortcut">Ctrl+O</span></li>
            <li class="menubar__separator" role="separator" />
            <li role="menuitem" onClick={() => { close(); void handleGuardar(); }}>Guardar <span class="menubar__shortcut">Ctrl+S</span></li>
            <li role="menuitem" onClick={() => { close(); void handleGuardarComo(); }}>Guardar como... <span class="menubar__shortcut">Ctrl+Shift+S</span></li>
          </ul>
        )}
      </div>
      <div class="menubar__item" onClick={() => toggle("editar")} aria-haspopup="true">
        Editar
        {openMenu() === "editar" && (
          <ul class="menubar__dropdown" role="menu" onMouseLeave={close}>
            <li role="menuitem" onClick={() => { close(); document.execCommand("undo"); }}>Deshacer <span class="menubar__shortcut">Ctrl+Z</span></li>
            <li role="menuitem" onClick={() => { close(); document.execCommand("redo"); }}>Rehacer <span class="menubar__shortcut">Ctrl+Y</span></li>
            <li class="menubar__separator" role="separator" />
            <li role="menuitem" onClick={() => { close(); props.onOpenSearch(); }}>Buscar <span class="menubar__shortcut">Ctrl+F</span></li>
            <li role="menuitem" onClick={() => { close(); props.onOpenReplace(); }}>Reemplazar <span class="menubar__shortcut">Ctrl+H</span></li>
          </ul>
        )}
      </div>
      <div class="menubar__item" onClick={() => toggle("ver")} aria-haspopup="true">
        Ver
        {openMenu() === "ver" && (
          <ul class="menubar__dropdown" role="menu" onMouseLeave={close}>
            <li role="menuitem" onClick={() => { close(); props.onOpenSettings(); }}>Personalizacion visual</li>
          </ul>
        )}
      </div>
      <div class="menubar__title">
        {editorState().fileName}{editorState().isModified ? " â€¢" : ""}
      </div>
      <div class="menubar__color">
        <ColorPicker activeColor={props.activeColor} onColorChange={props.onColorChange} />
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
  const [activeColor, setActiveColorSignal] = createSignal(getActiveColor());
  const [showLineNumbers, setShowLineNumbers] = createSignal(false);

  function handleColorChange(color: string): void {
    setActiveColor(color);
    setActiveColorSignal(color);
  }

  onMount(async () => {
    try {
      const prefs = await invoke<Preferences>("get_preferences");
      // Si el tema es del sistema, detectarlo
      if (prefs.theme === "system") {
        const systemTheme = await invoke<string>("get_system_theme");
        prefs.theme = systemTheme;
      }
      applyPreferences(prefs);
      setShowLineNumbers(prefs.show_line_numbers);
    } catch (e) {
      console.error("Error cargando preferencias:", e);
    }
  });

  function openSearch(): void { setSearchMode("search"); setShowSearch(true); }
  function openReplace(): void { setSearchMode("replace"); setShowSearch(true); }

  function handleContentChange(newContent: string): void {
    setEditorState((prev) => ({ ...prev, content: newContent, isModified: true }));
    const editor = document.querySelector(".editor-textarea") as HTMLElement | null;
    if (editor) editor.textContent = newContent;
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
        activeColor={activeColor()}
        onColorChange={handleColorChange}
      />
      <Show when={showLineNumbers()}>
        <LineGutter />
      </Show>
      <Editor />
      <StatusBar />
      <Show when={showSearch()}>
        <SearchPanel mode={searchMode()} onClose={() => setShowSearch(false)} getContent={() => editorState().content} onContentChange={handleContentChange} />
      </Show>
      <Show when={showSettings()}>
        <SettingsPanel onClose={() => {
          setShowSettings(false);
          invoke<Preferences>("get_preferences").then((p) => setShowLineNumbers(p.show_line_numbers)).catch(() => {});
        }} />
      </Show>
    </div>
  );
}
