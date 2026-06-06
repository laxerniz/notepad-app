import { createSignal, onMount, onCleanup, Show } from "solid-js";
import { cmdUpdateBuffer, cmdLoadColors, cmdSaveColors, ColorRange } from "../lib/tauri";
import { adjustRanges, addRange, applyRangesToDom, extractPlainText } from "../lib/colorRanges";

export interface EditorState {
  content: string;
  filePath: string | null;
  fileName: string;
  isModified: boolean;
  cursorLine: number;
  cursorCol: number;
  totalLines: number;
  totalChars: number;
  isLoading: boolean;
  fileSize: number;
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
  isLoading: false,
  fileSize: 0,
});

let colorRanges: ColorRange[] = [];
let activeColor = "#d4d4d4";

export function setActiveColor(color: string): void { activeColor = color; }
export function getActiveColor(): string { return activeColor; }
export function getColorRanges(): ColorRange[] { return colorRanges; }

export function setEditorContent(
  content: string,
  filePath: string | null,
  fileName: string,
  fileSize = 0,
  ranges: ColorRange[] = []
): void {
  colorRanges = ranges;
  setEditorState((prev) => ({
    ...prev, content, filePath, fileName, fileSize,
    isModified: false, isLoading: false,
    totalLines: content === "" ? 1 : content.split("\n").length,
    totalChars: content.length,
  }));
  // Renderizar contenido con colores en el div
  setTimeout(() => {
    const el = document.querySelector(".editor-textarea") as HTMLElement | null;
    if (!el) return;
    const defaultColor = getComputedStyle(document.documentElement).getPropertyValue("--color-text").trim() || "#d4d4d4";
    applyRangesToDom(el, content, ranges, defaultColor);
  }, 50);
}

export function setEditorLoading(loading: boolean): void {
  setEditorState((prev) => ({ ...prev, isLoading: loading }));
}

function formatFileSize(bytes: number): string {
  if (bytes === 0) return "";
  if (bytes < 1024) return bytes + " B";
  if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + " KB";
  return (bytes / (1024 * 1024)).toFixed(1) + " MB";
}

function getCursorOffset(el: HTMLElement): number {
  const sel = window.getSelection();
  if (!sel || sel.rangeCount === 0) return 0;
  const range = sel.getRangeAt(0);
  const preRange = range.cloneRange();
  preRange.selectNodeContents(el);
  preRange.setEnd(range.startContainer, range.startOffset);
  return preRange.toString().length;
}

function updateCursorFromDiv(el: HTMLElement): void {
  const text = extractPlainText(el);
  const offset = getCursorOffset(el);
  const textBefore = text.substring(0, offset);
  const lines = textBefore.split("\n");
  setEditorState((prev) => ({
    ...prev,
    cursorLine: lines.length,
    cursorCol: (lines[lines.length - 1] ?? "").length + 1,
    totalLines: text === "" ? 1 : text.split("\n").length,
    totalChars: text.length,
  }));
}

export default function Editor() {
  let editorRef: HTMLDivElement | undefined;
  let syncTimer: ReturnType<typeof setTimeout> | undefined;
  let lastOffset = 0;
  let lastLength = 0;
  let isComposing = false;

  function handleBeforeInput(event: InputEvent): void {
    // Aplicar color activo antes de insertar texto
    if (event.inputType === "insertText" || event.inputType === "insertCompositionText") {
      document.execCommand("styleWithCSS", false, "true");
      document.execCommand("foreColor", false, activeColor);
    }
  }

  function handleInput(event: InputEvent): void {
    if (!editorRef || isComposing) return;
    const text = extractPlainText(editorRef);
    const currentOffset = getCursorOffset(editorRef);
    const delta = text.length - lastLength;
    if (delta !== 0) {
      colorRanges = adjustRanges(colorRanges, lastOffset, delta);
      if (delta > 0) {
        const newStart = currentOffset - delta;
        colorRanges = addRange(colorRanges, { start: newStart, end: currentOffset, color: activeColor });
      }
    }
    lastOffset = currentOffset;
    lastLength = text.length;
    setEditorState((prev) => ({ ...prev, content: text, isModified: true }));
    updateCursorFromDiv(editorRef);
    if (syncTimer) clearTimeout(syncTimer);
    syncTimer = setTimeout(() => { cmdUpdateBuffer(text).catch(console.error); }, 500);
  }

  function handleKeyDown(event: KeyboardEvent): void {
    if (event.key === "Tab") {
      event.preventDefault();
      document.execCommand("styleWithCSS", false, "true");
      document.execCommand("foreColor", false, activeColor);
      document.execCommand("insertText", false, "  ");
    }
  }

  function handleSelectionChange(): void {
    if (editorRef) updateCursorFromDiv(editorRef);
  }

  onMount(() => {
    if (editorRef) {
      editorRef.focus();
      document.execCommand("styleWithCSS", false, "true");
      document.execCommand("foreColor", false, activeColor);
      document.addEventListener("selectionchange", handleSelectionChange);
      const text = editorState().content;
      if (text) {
        lastLength = text.length;
        const defaultColor = getComputedStyle(document.documentElement).getPropertyValue("--color-text").trim() || "#d4d4d4";
        applyRangesToDom(editorRef, text, colorRanges, defaultColor);
      }
    }
  });

  onCleanup(() => {
    document.removeEventListener("selectionchange", handleSelectionChange);
    if (syncTimer) clearTimeout(syncTimer);
  });

  return (
    <div class="editor-container">
      <Show when={editorState().isLoading}>
        <div class="editor-loader">
          <div class="editor-loader__spinner" />
          <span class="editor-loader__text">Cargando archivo...</span>
        </div>
      </Show>
      <Show when={!editorState().isLoading}>
        <div
          ref={editorRef}
          class="editor-textarea"
          contenteditable="true"
          onBeforeInput={handleBeforeInput}
          onInput={handleInput}
          onKeyDown={handleKeyDown}
          onClick={handleSelectionChange}
          spellcheck={false}
          aria-label="Editor de texto"
          aria-multiline="true"
          data-placeholder="Comenzar a escribir..."
        />
        <Show when={editorState().fileSize > 0}>
          <div class="editor-filesize">
            {formatFileSize(editorState().fileSize)}
          </div>
        </Show>
      </Show>
    </div>
  );
}
