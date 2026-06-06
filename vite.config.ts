import { defineConfig } from "vite";
import solidPlugin from "vite-plugin-solid";

export default defineConfig({
  plugins: [solidPlugin()],

  // Tauri espera que el frontend corra en este puerto durante desarrollo
  server: {
    port: 1420,
    strictPort: true,
    // Necesario para que Tauri pueda conectarse al dev server en Windows
    host: "localhost",
  },

  // En producción, Tauri sirve los archivos desde dist/
  build: {
    target: "esnext",
    outDir: "dist",
    // No minificar en desarrollo para facilitar el debugging
    minify: process.env.NODE_ENV === "production" ? "esbuild" : false,
  },

  // Permite que las importaciones de @tauri-apps/* funcionen correctamente
  clearScreen: false,

  envPrefix: ["VITE_", "TAURI_"],
});