import { invoke } from "@tauri-apps/api/core";
import { open as openDialog, save as saveDialog } from "@tauri-apps/plugin-dialog";

export interface FileContent {
  content: string;
  file_path: string;
  file_name: string;
  file_size: number;
  is_large: boolean;
}

export interface CommandResult {
  success: boolean;
  message: string;
}

export interface ColorRange {
  start: number;
  end: number;
  color: string;
}

const FILE_FILTERS = [
  {
    name: "Todos los archivos soportados",
    extensions: ["txt","md","json","csv","log","rs","js","ts","html","css","xml","yaml","toml"],
  },
  { name: "Texto", extensions: ["txt"] },
  { name: "Markdown", extensions: ["md"] },
  { name: "Todos los archivos", extensions: ["*"] },
];

export async function openFileDialog(): Promise<string | null> {
  const selected = await openDialog({ multiple: false, filters: FILE_FILTERS });
  if (typeof selected === "string") return selected;
  return null;
}

export async function saveFileDialog(defaultName = "sin-titulo.txt"): Promise<string | null> {
  const path = await saveDialog({ defaultPath: defaultName, filters: FILE_FILTERS });
  return path ?? null;
}

export async function cmdNewFile(): Promise<CommandResult> {
  return invoke<CommandResult>("new_file");
}

export async function cmdOpenFile(path: string): Promise<FileContent> {
  return invoke<FileContent>("open_file", { path });
}

export async function cmdSaveFile(content: string): Promise<CommandResult> {
  return invoke<CommandResult>("save_file", { content });
}

export async function cmdSaveFileAs(path: string, content: string): Promise<CommandResult> {
  return invoke<CommandResult>("save_file_as", { path, content });
}

export async function cmdUpdateBuffer(content: string): Promise<void> {
  await invoke<CommandResult>("update_buffer", { content });
}

export async function cmdLoadColors(filePath: string): Promise<ColorRange[]> {
  return invoke<ColorRange[]>("load_colors", { filePath });
}

export async function cmdSaveColors(filePath: string, ranges: ColorRange[]): Promise<CommandResult> {
  return invoke<CommandResult>("save_colors", { filePath, ranges });
}
