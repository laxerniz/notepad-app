$p = "C:\Users\KayZen\Downloads\notepad-app\src\app.css"
$extra = @'

/* ===================================================
   LOADER DE ARCHIVOS GRANDES
   =================================================== */
.editor-loader {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  background-color: var(--color-bg);
  gap: 16px;
}

.editor-loader__spinner {
  width: 36px;
  height: 36px;
  border: 3px solid var(--color-border);
  border-top-color: var(--color-accent);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.editor-loader__text {
  font-size: 13px;
  color: var(--color-menubar-text);
  font-family: "Segoe UI", sans-serif;
  opacity: 0.7;
}

/* Indicador de tamano de archivo en esquina del editor */
.editor-filesize {
  position: absolute;
  bottom: 28px;
  right: 16px;
  font-size: 11px;
  color: var(--color-menubar-text);
  opacity: 0.4;
  pointer-events: none;
  font-family: "Segoe UI", sans-serif;
}

/* Contenedor del editor necesita position relative para el filesize */
.editor-container {
  position: relative;
}
'@
$existing = [System.IO.File]::ReadAllText($p, [System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText($p, $existing + $extra, [System.Text.UTF8Encoding]::new($false))
Write-Host "CSS fase 6 agregado OK"
