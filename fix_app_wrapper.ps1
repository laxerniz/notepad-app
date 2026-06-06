$p = "C:\Users\KayZen\Downloads\notepad-app\src\App.tsx"
$content = [System.IO.File]::ReadAllText($p, [System.Text.UTF8Encoding]::new($false))

$oldBlock = "      <Show when={showLineNumbers()}>
        <LineGutter />
      </Show>
      <Editor />"

$newBlock = "      <div class=" + [char]34 + "editor-wrapper" + [char]34 + ">
        <Show when={showLineNumbers()}>
          <LineGutter />
        </Show>
        <Editor />
      </div>"

$content = $content.Replace($oldBlock, $newBlock)
[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "App.tsx wrapper OK"
