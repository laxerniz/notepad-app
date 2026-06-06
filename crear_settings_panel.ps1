$p = "C:\Users\KayZen\Downloads\notepad-app\src\components\SettingsPanel.tsx"
$content = @"
import { createSignal, onMount } from "solid-js";
import { invoke } from "@tauri-apps/api/core";

interface Preferences {
  color_bg: string;
  color_text: string;
  font_family: string;
  font_size: number;
  opacity: number;
}

interface SettingsPanelProps {
  onClose: () => void;
}

const DEFAULT_PREFS: Preferences = {
  color_bg: "#1e1e1e",
  color_text: "#d4d4d4",
  font_family: "Consolas, monospace",
  font_size: 14,
  opacity: 1.0,
};

const FONT_OPTIONS = [
  "Consolas, monospace",
  "Courier New, monospace",
  "JetBrains Mono, monospace",
  "Fira Code, monospace",
  "Cascadia Code, monospace",
  "Segoe UI, sans-serif",
  "Arial, sans-serif",
];

// Aplica las preferencias como variables CSS en el documento
function applyPreferences(prefs: Preferences): void {
  const root = document.documentElement;
  root.style.setProperty("--color-bg", prefs.color_bg);
  root.style.setProperty("--color-text", prefs.color_text);
  root.style.setProperty("--color-scrollbar-track", prefs.color_bg);
  root.style.setProperty("--font-family", prefs.font_family);
  root.style.setProperty("--font-size", prefs.font_size + "px");
  root.style.setProperty("--window-opacity", prefs.opacity.toString());
}

export default function SettingsPanel(props: SettingsPanelProps) {
  const [prefs, setPrefs] = createSignal<Preferences>({ ...DEFAULT_PREFS });
  const [saving, setSaving] = createSignal(false);

  onMount(async () => {
    try {
      const loaded = await invoke<Preferences>("get_preferences");
      setPrefs(loaded);
      applyPreferences(loaded);
    } catch (e) {
      console.error("Error cargando preferencias:", e);
    }
  });

  function handleChange<K extends keyof Preferences>(key: K, value: Preferences[K]): void {
    const updated = { ...prefs(), [key]: value };
    setPrefs(updated);
    applyPreferences(updated);
  }

  async function handleGuardar(): Promise<void> {
    setSaving(true);
    try {
      await invoke("set_preferences", { preferences: prefs() });
      props.onClose();
    } catch (e) {
      console.error("Error guardando preferencias:", e);
    } finally {
      setSaving(false);
    }
  }

  function handleRestaurar(): void {
    setPrefs({ ...DEFAULT_PREFS });
    applyPreferences(DEFAULT_PREFS);
  }

  return (
    <div class="settings-overlay" onClick={(e) => { if (e.target === e.currentTarget) props.onClose(); }}>
      <div class="settings-panel" role="dialog" aria-label="Configuracion visual">
        <div class="settings-panel__title">Personalizacion Visual</div>

        <div class="settings-group">
          <label>Color de fondo</label>
          <input
            type="color"
            value={prefs().color_bg}
            onInput={(e) => handleChange("color_bg", e.currentTarget.value)}
          />
        </div>

        <div class="settings-group">
          <label>Color de texto</label>
          <input
            type="color"
            value={prefs().color_text}
            onInput={(e) => handleChange("color_text", e.currentTarget.value)}
          />
        </div>

        <div class="settings-group">
          <label>Fuente</label>
          <select
            value={prefs().font_family}
            onChange={(e) => handleChange("font_family", e.currentTarget.value)}
          >
            {FONT_OPTIONS.map((f) => (
              <option value={f}>{f.split(",")[0]}</option>
            ))}
          </select>
        </div>

        <div class="settings-group">
          <label>Tamano de fuente (px)</label>
          <input
            type="number"
            min="8"
            max="32"
            value={prefs().font_size}
            onInput={(e) => handleChange("font_size", parseInt(e.currentTarget.value) || 14)}
          />
        </div>

        <div class="settings-group">
          <label>Opacidad de la ventana</label>
          <input
            type="range"
            min="0.2"
            max="1"
            step="0.05"
            value={prefs().opacity}
            onInput={(e) => handleChange("opacity", parseFloat(e.currentTarget.value))}
          />
          <div class="settings-range-value">{Math.round(prefs().opacity * 100)}%</div>
        </div>

        <div class="settings-actions">
          <button class="settings-btn settings-btn--secondary" onClick={handleRestaurar}>
            Restaurar
          </button>
          <button class="settings-btn settings-btn--secondary" onClick={props.onClose}>
            Cancelar
          </button>
          <button class="settings-btn settings-btn--primary" onClick={handleGuardar} disabled={saving()}>
            {saving() ? "Guardando..." : "Guardar"}
          </button>
        </div>
      </div>
    </div>
  );
}
"@
[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "SettingsPanel.tsx OK"
Get-Content $p -TotalCount 2
