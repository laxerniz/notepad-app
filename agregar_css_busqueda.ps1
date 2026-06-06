$p = "C:\Users\KayZen\Downloads\notepad-app\src\app.css"
$extra = @"

/* ===================================================
   MODAL DE BUSQUEDA Y REEMPLAZO
   Usa variables --panel-* para aislarse del theming
   =================================================== */
.search-panel {
  position: fixed;
  top: 36px;
  right: 16px;
  z-index: 400;
  background-color: var(--panel-bg);
  border: 1px solid var(--panel-border);
  border-radius: 6px;
  padding: 12px 16px;
  width: 360px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.5);
  color: var(--panel-text);
}

.search-panel__header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 10px;
}

.search-panel__title {
  font-size: 13px;
  font-weight: 600;
  color: var(--panel-text);
}

.search-panel__close {
  background: none;
  border: none;
  color: var(--panel-text);
  cursor: pointer;
  font-size: 16px;
  padding: 0 4px;
  opacity: 0.7;
  line-height: 1;
}

.search-panel__close:hover { opacity: 1; }

.search-row {
  display: flex;
  gap: 6px;
  margin-bottom: 8px;
  align-items: center;
}

.search-input {
  flex: 1;
  padding: 5px 8px;
  background-color: var(--panel-surface);
  color: var(--panel-text);
  border: 1px solid var(--panel-border);
  border-radius: 4px;
  font-size: 13px;
  outline: none;
  font-family: "Segoe UI", sans-serif;
}

.search-input:focus { border-color: var(--panel-accent); }

.search-input--match {
  border-color: #4ec94e;
}

.search-input--no-match {
  border-color: #e05555;
}

.search-btn {
  padding: 5px 10px;
  border: 1px solid var(--panel-border);
  border-radius: 4px;
  background-color: var(--panel-btn-secondary);
  color: var(--panel-text);
  font-size: 12px;
  cursor: pointer;
  white-space: nowrap;
  font-family: "Segoe UI", sans-serif;
  transition: opacity 0.1s ease;
}

.search-btn:hover { opacity: 0.8; }

.search-btn--primary {
  background-color: var(--panel-accent);
  color: #ffffff;
  border-color: var(--panel-accent);
}

.search-options {
  display: flex;
  gap: 12px;
  margin-bottom: 8px;
}

.search-option {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 12px;
  color: var(--panel-text);
  cursor: pointer;
  user-select: none;
  opacity: 0.8;
}

.search-option input[type="checkbox"] {
  accent-color: var(--panel-accent);
  cursor: pointer;
}

.search-status {
  font-size: 11px;
  color: var(--panel-text);
  opacity: 0.6;
  margin-top: 4px;
  min-height: 16px;
}

/* Resaltado de coincidencias en el editor */
.editor-highlight-overlay {
  position: absolute;
  pointer-events: none;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
}
"@
$existing = [System.IO.File]::ReadAllText($p, [System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText($p, $existing + $extra, [System.Text.UTF8Encoding]::new($false))
Write-Host "CSS busqueda agregado OK"
