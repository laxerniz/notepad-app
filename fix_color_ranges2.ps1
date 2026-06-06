$p = "C:\Users\KayZen\Downloads\notepad-app\src\lib\colorRanges.ts"
$q = [char]34
$sq = [char]39
$content = @"
export interface ColorRange {
  start: number;
  end: number;
  color: string;
}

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
    } else {
      merged.push({ ...curr });
    }
  }
  return merged;
}

export function rangesToHtml(text: string, ranges: ColorRange[], defaultColor: string): string {
  if (ranges.length === 0) return textToHtmlSegment(text, defaultColor);
  let result = "";
  let cursor = 0;
  const sorted = [...ranges].sort((a, b) => a.start - b.start);
  for (const range of sorted) {
    if (range.start > cursor) result += textToHtmlSegment(text.slice(cursor, range.start), defaultColor);
    result += textToHtmlSegment(text.slice(range.start, range.end), range.color);
    cursor = range.end;
  }
  if (cursor < text.length) result += textToHtmlSegment(text.slice(cursor), defaultColor);
  return result;
}

function textToHtmlSegment(text: string, color: string): string {
  if (!text) return "";
  return `<span style="color:` + color + `">` + escapeHtml(text) + `</span>`;
}

export function extractPlainText(el: HTMLElement): string {
  let text = "";
  for (const node of Array.from(el.childNodes)) {
    if (node.nodeType === Node.TEXT_NODE) {
      text += node.textContent ?? "";
    } else if (node.nodeName === "SPAN") {
      text += (node as HTMLElement).textContent ?? "";
    } else if (node.nodeName === "BR") {
      text += "\n";
    } else if (node.nodeName === "DIV" || node.nodeName === "P") {
      text += "\n" + ((node as HTMLElement).textContent ?? "");
    }
  }
  return text;
}

export function escapeHtml(text: string): string {
  return text
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/\n/g, "<br>");
}
"@
[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($false))
Write-Host "colorRanges.ts OK"
Get-Content $p -TotalCount 2
