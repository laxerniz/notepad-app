import { createSignal, onMount } from "solid-js";
import { invoke } from "@tauri-apps/api/core";

interface Preferences {
  color_bg: string;
  color_text: string;
  font_family: string;
  font_size: number;
  opacity: number;
  bg_alpha: number;
  theme: string;
  show_line_numbers: boolean;
}

interface SettingsPanelProps { onClose: () => void; }

const DEFAULT_PREFS: Preferences = {
  color_bg: "#1e1e1e",
  color_text: "#d4d4d4",
  font_family: "Consolas, monospace",
  font_size: 14,
  opacity: 1.0,
  bg_alpha: 1.0,
  theme: "dark",
  show_line_numbers: false,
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

export function applyPreferences(prefs: Preferences): void {
  const root = document.documentElement;
  root.style.setProperty("--color-bg", prefs.color_bg);
  root.style.setProperty("--color-text", prefs.color_text);
  root.style.setProperty("--color-scrollbar-track", prefs.color_bg);
  root.style.setProperty("--font-family", prefs.font_family);
  root.style.setProperty("--font-size", prefs.font_size + "px");
  root.style.setProperty("--window-opacity", prefs.opacity.toString());
  root.style.setProperty("--bg-alpha", prefs.bg_alpha.toString());
  // Aplicar tema
  if (prefs.theme === "light") {
    root.setAttribute("data-theme", "light");
  } else {
    root.setAttribute("data-theme", "dark");
  }
  // Numeracion de lineas
  if (prefs.show_line_numbers) {
    root.setAttribute("data-line-numbers", "true");
  } else {
    root.removeAttribute("data-line-numbers");
  }
  // Transparencia del fondo
  const bgColor = hexToRgba(prefs.color_bg, prefs.bg_alpha);
  root.style.setProperty("--color-bg-transparent", bgColor);
}

function hexToRgba(hex: string, alpha: number): string {
  const r = parseInt(hex.slice(1, 3), 16);
  const g = parseInt(hex.slice(3, 5), 16);
  const b = parseInt(hex.slice(5, 7), 16);
  return "rgba(" + r + ", " + g + ", " + b + ", " + alpha + ")";
}

export default function SettingsPanel(props: SettingsPanelProps) {
  const [prefs, setPrefs] = createSignal<Preferences>({ ...DEFAULT_PREFS });
  const [saving, setSaving] = createSignal(false);

  onMount(async () => {
    try {
      const loaded = await invoke<Preferences>("get_preferences");
      setPrefs(loaded);
      applyPreferences(loaded);
    } catch (e) { console.error(e); }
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
    } catch (e) { console.error(e); }
    finally { setSaving(false); }
  }

  function handleRestaurar(): void {
    setPrefs({ ...DEFAULT_PREFS });
    applyPreferences(DEFAULT_PREFS);
  }

  return (
    <div class="settings-overlay" onClick={(e) => { if (e.target === e.currentTarget) props.onClose(); }}>
      <div class="settings-panel" role="dialog">
        <div class="settings-panel__title">Personalizacion Visual</div>

        <div class="settings-group">
          <label>Tema</label>
          <select value={prefs().theme} onChange={(e) => handleChange("theme", e.currentTarget.value)}>
            <option value="dark">Oscuro</option>
            <option value="light">Claro</option>
            <option value="system">Seguir sistema</option>
          </select>
        </div>

        <div class="settings-group">
          <label>Color de fondo</label>
          <input type="color" value={prefs().color_bg} onInput={(e) => handleChange("color_bg", e.currentTarget.value)} />
        </div>

        <div class="settings-group">
          <label>Transparencia del fondo</label>
          <input type="range" min="0" max="1" step="0.05" value={prefs().bg_alpha} onInput={(e) => handleChange("bg_alpha", parseFloat(e.currentTarget.value))} />
          <div class="settings-range-value">{Math.round(prefs().bg_alpha * 100)}%</div>
        </div>

        <div class="settings-group">
          <label>Color de texto</label>
          <input type="color" value={prefs().color_text} onInput={(e) => handleChange("color_text", e.currentTarget.value)} />
        </div>

        <div class="settings-group">
          <label>Fuente</label>
          <select value={prefs().font_family} onChange={(e) => handleChange("font_family", e.currentTarget.value)}>
            {FONT_OPTIONS.map((f) => <option value={f}>{f.split(",")[0]}</option>)}
          </select>
        </div>

        <div class="settings-group">
          <label>Tamano de fuente (px)</label>
          <input type="number" min="8" max="32" value={prefs().font_size} onInput={(e) => handleChange("font_size", parseInt(e.currentTarget.value) || 14)} />
        </div>

        <div class="settings-group">
          <label>Opacidad de la ventana</label>
          <input type="range" min="0.2" max="1" step="0.05" value={prefs().opacity} onInput={(e) => handleChange("opacity", parseFloat(e.currentTarget.value))} />
          <div class="settings-range-value">{Math.round(prefs().opacity * 100)}%</div>
        </div>

        <div class="settings-group">
          <label class="settings-checkbox-label">
            <input type="checkbox" checked={prefs().show_line_numbers} onChange={(e) => handleChange("show_line_numbers", e.currentTarget.checked)} />
            Mostrar numeracion de lineas
          </label>
        </div>

        <div class="settings-actions">
          <button class="settings-btn settings-btn--secondary" onClick={handleRestaurar}>Restaurar</button>
          <button class="settings-btn settings-btn--secondary" onClick={props.onClose}>Cancelar</button>
          <button class="settings-btn settings-btn--primary" onClick={handleGuardar} disabled={saving()}>
            {saving() ? "Guardando..." : "Guardar"}
          </button>
        </div>
      </div>
    </div>
  );
}
