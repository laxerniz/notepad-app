import { render } from "solid-js/web";
import App from "./App";
import "./app.css";

const root = document.getElementById("root");

if (!root) {
  throw new Error(
    "No se encontró el elemento #root en el DOM. Verificá que index.html contiene <div id='root'></div>"
  );
}

render(() => <App />, root);