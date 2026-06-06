$p = "C:\Users\KayZen\Downloads\notepad-app\src-tauri\capabilities\default.json"
New-Item -ItemType Directory -Force -Path "C:\Users\KayZen\Downloads\notepad-app\src-tauri\capabilities" | Out-Null
$content = @"
{
  "$schema": "https://schema.tauri.app/config/2",
  "identifier": "default",
  "description": "Permisos por defecto para el Bloc de Notas",
  "windows": ["main"],
  "permissions": [
    "core:default",
    "dialog:allow-open",
    "dialog:allow-save",
    "fs:allow-read-text-file",
    "fs:allow-write-text-file",
    "fs:allow-exists"
  ]
}
"@
[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "capabilities/default.json OK"
Get-Content $p
