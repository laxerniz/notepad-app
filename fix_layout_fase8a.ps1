$p = "C:\Users\KayZen\Downloads\notepad-app\src\app.css"
$content = [System.IO.File]::ReadAllText($p, [System.Text.UTF8Encoding]::new($false))

# Reemplazar la seccion de numeracion de lineas incorrecta
$oldSection = "[data-line-numbers=`"true`"] .editor-container {
  display: grid;
  grid-template-columns: 48px 1fr;
}"

$newSection = "/* Layout del editor con gutter */
.editor-wrapper {
  flex: 1;
  display: flex;
  flex-direction: row;
  overflow: hidden;
  background-color: var(--color-bg-transparent);
}

.editor-gutter {
  display: none;
  flex-direction: column;
  background-color: var(--color-surface);
  border-right: 1px solid var(--color-border);
  padding: 16px 0;
  text-align: right;
  font-family: var(--font-family);
  font-size: var(--font-size);
  line-height: var(--line-height);
  color: var(--color-border);
  user-select: none;
  overflow: hidden;
  min-width: 48px;
  flex-shrink: 0;
}

[data-line-numbers=`"true`"] .editor-gutter {
  display: flex;
}"

$content = $content.Replace($oldSection, $newSection)

# Corregir editor-container para que no tenga display grid
$content = $content.Replace(
    ".editor-container {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  background-color: var(--color-bg);
}",
    ".editor-container {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  background-color: var(--color-bg-transparent);
}"
)

[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "CSS layout corregido OK"
