$p = "C:\Users\KayZen\Downloads\notepad-app\src\components\SearchPanel.tsx"
$content = @"
import { createSignal, onMount, onCleanup, createEffect } from "solid-js";
import { invoke } from "@tauri-apps/api/core";

interface SearchMatch {
  start: number;
  end: number;
  line: number;
}

interface SearchResult {
  matches: SearchMatch[];
  total: number;
}

interface ReplaceResult {
  new_content: string;
  replacements: number;
}

interface SearchPanelProps {
  onClose: () => void;
  getContent: () => string;
  onContentChange: (newContent: string) => void;
  mode: "search" | "replace";
}

export default function SearchPanel(props: SearchPanelProps) {
  const [query, setQuery] = createSignal("");
  const [replacement, setReplacement] = createSignal("");
  const [useRegex, setUseRegex] = createSignal(false);
  const [caseSensitive, setCaseSensitive] = createSignal(false);
  const [matches, setMatches] = createSignal<SearchMatch[]>([]);
  const [currentMatch, setCurrentMatch] = createSignal(0);
  const [status, setStatus] = createSignal("");
  const [inputClass, setInputClass] = createSignal("search-input");

  let queryInputRef: HTMLInputElement | undefined;
  let searchTimer: ReturnType<typeof setTimeout> | undefined;

  onMount(() => {
    if (queryInputRef) queryInputRef.focus();
  });

  onCleanup(() => {
    if (searchTimer) clearTimeout(searchTimer);
  });

  // Ejecuta la busqueda cada vez que cambia el query, regex o case
  createEffect(() => {
    const q = query();
    const regex = useRegex();
    const cs = caseSensitive();
    if (searchTimer) clearTimeout(searchTimer);
    if (!q) {
      setMatches([]);
      setStatus("");
      setInputClass("search-input");
      return;
    }
    searchTimer = setTimeout(async () => {
      try {
        const result = await invoke<SearchResult>("search_text", {
          content: props.getContent(),
          query: q,
          useRegex: regex,
          caseSensitive: cs,
        });
        setMatches(result.matches);
        setCurrentMatch(0);
        if (result.total === 0) {
          setStatus("Sin resultados");
          setInputClass("search-input search-input--no-match");
        } else {
          setStatus("1 de " + result.total + " coincidencias");
          setInputClass("search-input search-input--match");
          scrollToMatch(result.matches[0]);
        }
      } catch (e) {
        setStatus("Error: " + String(e));
        setInputClass("search-input search-input--no-match");
      }
    }, 300);
  });

  function scrollToMatch(match: SearchMatch): void {
    const textarea = document.querySelector(".editor-textarea") as HTMLTextAreaElement | null;
    if (!textarea) return;
    textarea.focus();
    textarea.setSelectionRange(match.start, match.end);
    // Scroll aproximado basado en numero de linea
    const lineHeight = 22;
    textarea.scrollTop = (match.line - 3) * lineHeight;
  }

  function handleNext(): void {
    const m = matches();
    if (m.length === 0) return;
    const next = (currentMatch() + 1) % m.length;
    setCurrentMatch(next);
    setStatus((next + 1) + " de " + m.length + " coincidencias");
    scrollToMatch(m[next]!);
  }

  function handlePrev(): void {
    const m = matches();
    if (m.length === 0) return;
    const prev = (currentMatch() - 1 + m.length) % m.length;
    setCurrentMatch(prev);
    setStatus((prev + 1) + " de " + m.length + " coincidencias");
    scrollToMatch(m[prev]!);
  }

  async function handleReplace(): Promise<void> {
    if (!query()) return;
    try {
      const result = await invoke<ReplaceResult>("replace_text", {
        content: props.getContent(),
        query: query(),
        replacement: replacement(),
        useRegex: useRegex(),
        caseSensitive: caseSensitive(),
        replaceAll: false,
      });
      if (result.replacements > 0) {
        props.onContentChange(result.new_content);
        setStatus("Reemplazado 1 coincidencia");
      } else {
        setStatus("Sin coincidencias para reemplazar");
      }
    } catch (e) {
      setStatus("Error: " + String(e));
    }
  }

  async function handleReplaceAll(): Promise<void> {
    if (!query()) return;
    try {
      const result = await invoke<ReplaceResult>("replace_text", {
        content: props.getContent(),
        query: query(),
        replacement: replacement(),
        useRegex: useRegex(),
        caseSensitive: caseSensitive(),
        replaceAll: true,
      });
      props.onContentChange(result.new_content);
      setStatus("Reemplazadas " + result.replacements + " coincidencias");
    } catch (e) {
      setStatus("Error: " + String(e));
    }
  }

  function handleKeyDown(e: KeyboardEvent): void {
    if (e.key === "Escape") { props.onClose(); return; }
    if (e.key === "Enter" && !e.shiftKey) { e.preventDefault(); handleNext(); }
    if (e.key === "Enter" && e.shiftKey) { e.preventDefault(); handlePrev(); }
  }

  return (
    <div class="search-panel" onKeyDown={handleKeyDown}>
      <div class="search-panel__header">
        <span class="search-panel__title">
          {props.mode === "search" ? "Buscar" : "Buscar y Reemplazar"}
        </span>
        <button class="search-panel__close" onClick={props.onClose} aria-label="Cerrar">✕</button>
      </div>

      <div class="search-row">
        <input
          ref={queryInputRef}
          class={inputClass()}
          type="text"
          placeholder="Buscar..."
          value={query()}
          onInput={(e) => setQuery(e.currentTarget.value)}
        />
        <button class="search-btn" onClick={handlePrev} title="Anterior (Shift+Enter)">↑</button>
        <button class="search-btn" onClick={handleNext} title="Siguiente (Enter)">↓</button>
      </div>

      {props.mode === "replace" && (
        <div class="search-row">
          <input
            class="search-input"
            type="text"
            placeholder="Reemplazar con..."
            value={replacement()}
            onInput={(e) => setReplacement(e.currentTarget.value)}
          />
          <button class="search-btn" onClick={handleReplace}>Uno</button>
          <button class="search-btn search-btn--primary" onClick={handleReplaceAll}>Todos</button>
        </div>
      )}

      <div class="search-options">
        <label class="search-option">
          <input
            type="checkbox"
            checked={caseSensitive()}
            onChange={(e) => setCaseSensitive(e.currentTarget.checked)}
          />
          Aa
        </label>
        <label class="search-option">
          <input
            type="checkbox"
            checked={useRegex()}
            onChange={(e) => setUseRegex(e.currentTarget.checked)}
          />
          .*  Regex
        </label>
      </div>

      <div class="search-status">{status()}</div>
    </div>
  );
}
"@
[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "SearchPanel.tsx OK"
Get-Content $p -TotalCount 2
