$p = "C:\Users\KayZen\Downloads\notepad-app\src\app.css"
$content = [System.IO.File]::ReadAllText($p, [System.Text.UTF8Encoding]::new($false))

# Hacer body y html transparentes para que la ventana muestre el fondo del sistema
$content = $content.Replace(
    "html, body { width: 100%; height: 100%; overflow: hidden; background-color: transparent; }
body { opacity: var(--window-opacity); transition: opacity 0.2s ease; }
#root { width: 100%; height: 100%; display: flex; flex-direction: column; }",
    "html, body { width: 100%; height: 100%; overflow: hidden; background-color: transparent; }
body { opacity: var(--window-opacity); transition: opacity 0.2s ease; background: transparent; }
#root { width: 100%; height: 100%; display: flex; flex-direction: column; background: transparent; }"
)

[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "Transparencia CSS OK"
