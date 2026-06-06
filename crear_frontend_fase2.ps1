# ---- Editor.tsx ----
$p1 = "C:\Users\KayZen\Downloads\notepad-app\src\components\Editor.tsx"
$editor = @"
import { createSignal, onMount, onCleanup } from "solid-js";
import { cmdUpdateBuffer } from "../lib/tauri";

export interface EditorState {
  content: string;
  filePath: string | null;
  fileName: string;
  isModified: boolean;
  cursorLine: number;
  cursorCol: number;
  totalLines: number;
  totalChars: number;
}

export const [editorState, setEditorState] = createSignal<EditorState>({
  content: "",
  filePath: null,
  fileName: "Sin titulo",
  isModified: false,
  cursorLine: 1,
  cursorCol: 1,
  totalLines: 1,
  totalChars: 0,
});

export function setEditorContent(content: string, filePath: string | null, fileName: string): void {
  setEditorState((prev) => ({
    ...prev,
    content,
    filePath,
    fileName,
    isModified: false,
    totalLines: content === "" ? 1 : content.split("\n").length,
    totalChars: content.length,
  }));
}

export default function Editor() {
  let textareaRef: HTMLTextAreaElement | undefined;
  let syncTimer: ReturnType<typeof setTimeout> | undefined;

  function updateCursorInfo(textarea: HTMLTextAreaElement): void {
    const text = textarea.value;
    const selStart = textarea.selectionStart;
    const textBeforeCursor = text.substring(0, selStart);
    const lines = textBeforeCursor.split("\n");
    const cursorLine = lines.length;
    const cursorCol = (lines[lines.length - 1] ?? "").length + 1;
    const totalLines = text === "" ? 1 : text.split("\n").length;
    setEditorState((prev) => ({
      ...prev,
      cursorLine,
      cursorCol,
      totalLines,
      totalChars: text.length,
    }));
  }

  function handleInput(event: InputEvent): void {
    const textarea = event.currentTarget as HTMLTextAreaElement;
    const newContent = textarea.value;
    setEditorState((prev) => ({ ...prev, content: newContent, isModified: true }));
    updateCursorInfo(textarea);
    if (syncTimer) clearTimeout(syncTimer);
    syncTimer = setTimeout(() => {
      cmdUpdateBuffer(newContent).catch(console.error);
    }, 500);
  }

  function handleKeyDown(event: KeyboardEvent): void {
    if (event.key === "Tab") {
      event.preventDefault();
      const textarea = event.currentTarget as HTMLTextAreaElement;
      const start = textarea.selectionStart;
      const end = textarea.selectionEnd;
      textarea.value = textarea.value.substring(0, start) + "  " + textarea.value.substring(end);
      textarea.selectionStart = start + 2;
      textarea.selectionEnd = start + 2;
      textarea.dispatchEvent(new Event("input", { bubbles: true }));
    }
  }

  function handleSelectionChange(): void {
    if (textareaRef) updateCursorInfo(textareaRef);
  }

  onMount(() => {
    if (textareaRef) {
      textareaRef.focus();
      document.addEventListener("selectionchange", handleSelectionChange);
    }
  });

  onCleanup(() => {
    document.removeEventListener("selectionchange", handleSelectionChange);
    if (syncTimer) clearTimeout(syncTimer);
  });

  return (
    <div class="editor-container">
      <textarea
        ref={textareaRef}
        class="editor-textarea"
        value={editorState().content}
        onInput={handleInput}
        onKeyDown={handleKeyDown}
        onClick={handleSelectionChange}
        spellcheck={false}
        autocomplete="off"
        autocorrect="off"
        autocapitalize="off"
        aria-label="Editor de texto"
        placeholder="Comenzá a escribir..."
      />
    </div>
  );
}
"@
[System.IO.File]::WriteAllText($p1, $editor, [System.Text.UTF8Encoding]::new($false))
Write-Host "Editor.tsx OK"

# ---- App.tsx ----
$p2 = "C:\Users\KayZen\Downloads\notepad-app\src\App.tsx"
$app = @"
import { createSignal } from "solid-js";
import Editor, { editorState, setEditorState, setEditorContent } from "./components/Editor";
import {
  openFileDialog,
  saveFileDialog,
  cmdNewFile,
  cmdOpenFile,
  cmdSaveFile,
  cmdSaveFileAs,
} from "./lib/tauri";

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

function MenuBar() {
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
            <li role="menuitem" onClick={close}>Deshacer <span class="menubar__shortcut">Ctrl+Z</span></li>
            <li role="menuitem" onClick={close}>Rehacer <span class="menubar__shortcut">Ctrl+Y</span></li>
            <li class="menubar__separator" role="separator" />
            <li role="menuitem" onClick={close}>Buscar <span class="menubar__shortcut">Ctrl+F</span></li>
            <li role="menuitem" onClick={close}>Reemplazar <span class="menubar__shortcut">Ctrl+H</span></li>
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
  const handleKeyDown = async (e: KeyboardEvent): Promise<void> => {
    if (e.ctrlKey && e.key === "n") { e.preventDefault(); await handleNuevo(); }
    if (e.ctrlKey && e.key === "o") { e.preventDefault(); await handleAbrir(); }
    if (e.ctrlKey && e.shiftKey && e.key === "S") { e.preventDefault(); await handleGuardarComo(); }
    else if (e.ctrlKey && e.key === "s") { e.preventDefault(); await handleGuardar(); }
  };

  return (
    <div onKeyDown={handleKeyDown} style={{ display: "contents" }}>
      <MenuBar />
      <Editor />
      <StatusBar />
    </div>
  );
}
"@
[System.IO.File]::WriteAllText($p2, $app, [System.Text.UTF8Encoding]::new($false))
Write-Host "App.tsx OK"
Write-Host "--- Fase 2 frontend completo ---"
