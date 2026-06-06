export interface ColorRange { start: number; end: number; color: string; }

export function adjustRanges(ranges: ColorRange[], offset: number, delta: number): ColorRange[] {
  return ranges
    .map((r) => {
      if (r.end <= offset) return r;
      if (r.start >= offset) return { ...r, start: r.start + delta, end: r.end + delta };
      return { ...r, end: Math.max(r.start, r.end + delta) };
    })
    .filter((r) => r.start < r.end);
}

export function addRange(ranges: ColorRange[], newRange: ColorRange): ColorRange[] {
  if (newRange.start >= newRange.end) return ranges;
  const filtered = ranges.filter((r) => !(r.start >= newRange.start && r.end <= newRange.end));
  const result = [...filtered, newRange].sort((a, b) => a.start - b.start);
  return mergeAdjacentRanges(result);
}

function mergeAdjacentRanges(ranges: ColorRange[]): ColorRange[] {
  if (ranges.length === 0) return [];
  const merged: ColorRange[] = [{ ...ranges[0]! }];
  for (let i = 1; i < ranges.length; i++) {
    const last = merged[merged.length - 1]!;
    const curr = ranges[i]!;
    if (last.color === curr.color && last.end >= curr.start) {
      last.end = Math.max(last.end, curr.end);
    } else { merged.push({ ...curr }); }
  }
  return merged;
}

// Aplica rangos de color directamente al DOM sin generar HTML string
export function applyRangesToDom(el: HTMLElement, text: string, ranges: ColorRange[], defaultColor: string): void {
  el.innerHTML = "";
  if (ranges.length === 0) {
    appendColoredLines(el, text, defaultColor);
    return;
  }
  let cursor = 0;
  const sorted = [...ranges].sort((a, b) => a.start - b.start);
  for (const range of sorted) {
    if (range.start > cursor) {
      appendColoredLines(el, text.slice(cursor, range.start), defaultColor);
    }
    appendColoredLines(el, text.slice(range.start, range.end), range.color);
    cursor = range.end;
  }
  if (cursor < text.length) {
    appendColoredLines(el, text.slice(cursor), defaultColor);
  }
}

// Agrega texto con color al elemento, manejando saltos de linea con <br>
function appendColoredLines(el: HTMLElement, text: string, color: string): void {
  if (!text) return;
  const lines = text.split("\n");
  lines.forEach((line, i) => {
    const span = document.createElement("span");
    span.style.color = color;
    span.textContent = line;
    el.appendChild(span);
    if (i < lines.length - 1) {
      el.appendChild(document.createElement("br"));
    }
  });
}

export function extractPlainText(el: HTMLElement): string {
  let text = "";
  for (const node of Array.from(el.childNodes)) {
    if (node.nodeType === Node.TEXT_NODE) { text += node.textContent ?? ""; }
    else if (node.nodeName === "SPAN") { text += (node as HTMLElement).textContent ?? ""; }
    else if (node.nodeName === "BR") { text += "\n"; }
    else if (node.nodeName === "DIV" || node.nodeName === "P") {
      text += "\n" + ((node as HTMLElement).textContent ?? "");
    }
  }
  return text;
}
