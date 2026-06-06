import { createSignal, Show } from "solid-js";

interface ColorPickerProps {
  activeColor: string;
  onColorChange: (color: string) => void;
}

// Colores predefinidos de acceso rapido
const PRESET_COLORS = [
  "#d4d4d4",
  "#ffffff",
  "#ff5555",
  "#ff9944",
  "#ffff55",
  "#55ff55",
  "#55ffff",
  "#5599ff",
  "#aa55ff",
  "#ff55aa",
];

export default function ColorPicker(props: ColorPickerProps) {
  const [showPalette, setShowPalette] = createSignal(false);

  function handlePreset(color: string): void {
    props.onColorChange(color);
    setShowPalette(false);
  }

  function handleCustom(e: Event): void {
    props.onColorChange((e.currentTarget as HTMLInputElement).value);
  }

  return (
    <div class="color-picker">
      <button
        class="color-picker__swatch"
        style={{ "background-color": props.activeColor }}
        onClick={() => setShowPalette((p) => !p)}
        title="Color de texto activo"
        aria-label="Seleccionar color de texto"
      />
      <Show when={showPalette()}>
        <div class="color-picker__palette" onMouseLeave={() => setShowPalette(false)}>
          <div class="color-picker__presets">
            {PRESET_COLORS.map((color) => (
              <button
                class="color-picker__preset"
                style={{ "background-color": color }}
                onClick={() => handlePreset(color)}
                title={color}
                aria-label={color}
              />
            ))}
          </div>
          <div class="color-picker__custom">
            <label class="color-picker__custom-label">
              Personalizado
            </label>
            <input
              type="color"
              class="color-picker__custom-input"
              value={props.activeColor}
              onInput={handleCustom}
            />
          </div>
        </div>
      </Show>
    </div>
  );
}
