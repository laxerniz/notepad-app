$p = "C:\Users\KayZen\Downloads\notepad-app\src\app.css"
$content = @"
/* ===================================================
   VARIABLES CSS GLOBALES
   =================================================== */
:root {
  --color-bg: #1e1e1e;
  --color-text: #d4d4d4;
  --color-surface: #252526;
  --color-border: #3c3c3c;
  --color-accent: #0078d4;
  --color-menubar-bg: #2d2d2d;
  --color-menubar-text: #cccccc;
  --color-menubar-hover: #3e3e3e;
  --color-statusbar-bg: #007acc;
  --color-statusbar-text: #ffffff;
  --color-scrollbar-thumb: #424242;
  --color-scrollbar-track: #1e1e1e;
  --font-family: "Consolas", "Courier New", monospace;
  --font-size: 14px;
  --line-height: 1.6;
  --window-opacity: 1;

  /* Variables fijas del panel — NUNCA se modifican por el theming */
  --panel-bg: #252526;
  --panel-text: #cccccc;
  --panel-border: #3c3c3c;
  --panel-surface: #1e1e1e;
  --panel-accent: #0078d4;
  --panel-btn-secondary: #3c3c3c;
}

/* ===================================================
   RESET Y BASE
   =================================================== */
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
html, body { width: 100%; height: 100%; overflow: hidden; background-color: transparent; }
body { opacity: var(--window-opacity); transition: opacity 0.2s ease; }
#root { width: 100%; height: 100%; display: flex; flex-direction: column; }

/* ===================================================
   SCROLLBAR
   =================================================== */
::-webkit-scrollbar { width: 10px; height: 10px; }
::-webkit-scrollbar-track { background: var(--color-scrollbar-track); }
::-webkit-scrollbar-thumb { background: var(--color-scrollbar-thumb); border-radius: 2px; }
::-webkit-scrollbar-thumb:hover { background: #555555; }

/* ===================================================
   BARRA DE MENU
   =================================================== */
.menubar {
  display: flex;
  align-items: center;
  background-color: var(--color-menubar-bg);
  color: var(--color-menubar-text);
  height: 30px;
  padding: 0 4px;
  user-select: none;
  flex-shrink: 0;
  border-bottom: 1px solid var(--color-border);
  position: relative;
  z-index: 100;
}

.menubar__item {
  padding: 0 10px;
  height: 100%;
  display: flex;
  align-items: center;
  cursor: pointer;
  font-size: 13px;
  border-radius: 3px;
  transition: background-color 0.1s ease;
  position: relative;
}

.menubar__item:hover { background-color: var(--color-menubar-hover); }

.menubar__title {
  flex: 1;
  text-align: center;
  font-size: 13px;
  color: var(--color-menubar-text);
  pointer-events: none;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  padding: 0 8px;
}

.menubar__dropdown {
  position: absolute;
  top: 100%;
  left: 0;
  z-index: 1000;
  background-color: var(--color-surface);
  border: 1px solid var(--color-border);
  border-radius: 3px;
  list-style: none;
  padding: 4px 0;
  min-width: 200px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.4);
}

.menubar__dropdown li[role="menuitem"] {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 5px 16px;
  font-size: 13px;
  color: var(--color-menubar-text);
  cursor: pointer;
  white-space: nowrap;
  transition: background-color 0.1s ease;
}

.menubar__dropdown li[role="menuitem"]:hover {
  background-color: var(--color-accent);
  color: #ffffff;
}

.menubar__shortcut { margin-left: 24px; font-size: 12px; opacity: 0.65; }
.menubar__separator { height: 1px; background-color: var(--color-border); margin: 4px 0; }

/* ===================================================
   EDITOR
   =================================================== */
.editor-container {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  background-color: var(--color-bg);
}

.editor-textarea {
  flex: 1;
  width: 100%;
  height: 100%;
  resize: none;
  border: none;
  outline: none;
  padding: 16px;
  background-color: var(--color-bg);
  color: var(--color-text);
  font-family: var(--font-family);
  font-size: var(--font-size);
  line-height: var(--line-height);
  white-space: pre-wrap;
  word-wrap: break-word;
  overflow-wrap: break-word;
  overflow-y: auto;
  overflow-x: hidden;
  will-change: scroll-position;
  caret-color: var(--color-accent);
}

.editor-textarea::selection { background-color: var(--color-accent); color: #ffffff; }
.editor-textarea:focus { outline: none; }

/* ===================================================
   BARRA DE ESTADO
   =================================================== */
.statusbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  background-color: var(--color-statusbar-bg);
  color: var(--color-statusbar-text);
  height: 22px;
  padding: 0 12px;
  font-size: 12px;
  flex-shrink: 0;
  user-select: none;
}

.statusbar__section { display: flex; align-items: center; gap: 16px; }

/* ===================================================
   PANEL DE CONFIGURACION — usa variables --panel-*
   completamente aisladas del theming del editor
   =================================================== */
.settings-overlay {
  position: fixed;
  inset: 0;
  background-color: rgba(0, 0, 0, 0.5);
  z-index: 500;
  display: flex;
  align-items: center;
  justify-content: center;
}

.settings-panel {
  background-color: var(--panel-bg);
  border: 1px solid var(--panel-border);
  border-radius: 6px;
  padding: 24px;
  width: 380px;
  max-height: 90vh;
  overflow-y: auto;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.6);
  color: var(--panel-text);
}

.settings-panel__title {
  font-size: 16px;
  font-weight: 600;
  margin-bottom: 20px;
  color: var(--panel-text);
  border-bottom: 1px solid var(--panel-border);
  padding-bottom: 12px;
}

.settings-group { margin-bottom: 16px; }

.settings-group label {
  display: block;
  font-size: 12px;
  color: var(--panel-text);
  margin-bottom: 6px;
  text-transform: uppercase;
  letter-spacing: 0.05em;
  opacity: 0.7;
}

.settings-group input[type="color"] {
  width: 100%;
  height: 36px;
  border: 1px solid var(--panel-border);
  border-radius: 4px;
  background: var(--panel-surface);
  cursor: pointer;
  padding: 2px;
}

.settings-group input[type="range"] {
  width: 100%;
  accent-color: var(--panel-accent);
}

.settings-group select,
.settings-group input[type="number"] {
  width: 100%;
  padding: 6px 10px;
  background-color: var(--panel-surface);
  color: var(--panel-text);
  border: 1px solid var(--panel-border);
  border-radius: 4px;
  font-size: 13px;
  outline: none;
  font-family: "Segoe UI", sans-serif;
}

.settings-group select:focus,
.settings-group input[type="number"]:focus {
  border-color: var(--panel-accent);
}

.settings-range-value {
  font-size: 12px;
  color: var(--panel-text);
  text-align: right;
  margin-top: 4px;
  opacity: 0.7;
}

.settings-actions {
  display: flex;
  gap: 8px;
  margin-top: 20px;
  padding-top: 16px;
  border-top: 1px solid var(--panel-border);
}

.settings-btn {
  flex: 1;
  padding: 8px 16px;
  border: none;
  border-radius: 4px;
  font-size: 13px;
  cursor: pointer;
  transition: opacity 0.1s ease;
  font-family: "Segoe UI", sans-serif;
}

.settings-btn:hover { opacity: 0.85; }

.settings-btn--primary {
  background-color: var(--panel-accent);
  color: #ffffff;
}

.settings-btn--secondary {
  background-color: var(--panel-btn-secondary);
  color: var(--panel-text);
}
"@
[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "app.css corregido OK"
