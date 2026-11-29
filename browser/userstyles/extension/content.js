// Applies this page's userstyles, the way Stylus does it:
// - The CSS is read synchronously at document_start (Stylus: a sync XHR of a
//   blob the background prepared), so it's in place before the first paint.
//   Here it's the build's own files: dist/index.json and
//   dist/css/<version>/<slug>.json (build.ts writes the CSS before the index).
// - URL matching follows Stylus's matcher.js: domain() is the host or a
//   subdomain, url() the URL with or without its #fragment, url-prefix() a
//   prefix, regexp() the whole URL (^(…)$). Code outside any section (kept as
//   url-prefix("") by the build) applies everywhere.
// - The sheet is a constructed stylesheet at the end of
//   document.adoptedStyleSheets (Stylus's "adoptedStyleSheets" mode): it
//   cascades after every stylesheet the page has or adds later, and the page's
//   CSP doesn't apply to it.
(() => {
  if (globalThis.__shellUserstyles) return globalThis.__shellUserstyles.refresh();

  const sheet = new CSSStyleSheet();
  let applied = null; // build version + matching sections, to skip no-op refreshes
  const cssCache = new Map(); // `${version}/${slug}` -> string[]

  function read(path) {
    const xhr = new XMLHttpRequest();
    xhr.open("GET", chrome.runtime.getURL(`dist/${path}`), false); // synchronous
    xhr.send();
    return JSON.parse(xhr.responseText);
  }

  function matches([type, value], url) {
    switch (type) {
      case "domain": {
        const host = location.hostname;
        return host === value || (host.endsWith(value) && host[host.length - value.length - 1] === ".");
      }
      case "url":
        return url === value || url.split("#", 1)[0] === value;
      case "url-prefix":
        return url.startsWith(value);
      case "regexp":
        try {
          return new RegExp(`^(${value})$`).test(url);
        } catch {
          return false;
        }
    }
    return false;
  }

  function refresh() {
    let index;
    try {
      index = read("index.json");
    } catch {
      return; // no build, or the extension was reloaded/removed
    }
    const url = location.href;
    const keys = [];
    const parts = [];
    let complete = true;
    for (const style of index.styles) {
      for (const [i, ms] of style.sections.entries()) {
        if (!ms.some((m) => matches(m, url))) continue;
        const k = `${index.version}/${style.slug}`;
        if (!cssCache.has(k)) {
          try {
            cssCache.set(k, read(`css/${k}.json`));
          } catch {
            complete = false; // gone with an older build; the next refresh retries
            continue;
          }
        }
        keys.push(`${style.slug}#${i}`);
        parts.push(cssCache.get(k)[i]);
      }
    }
    // Incomplete: keep what the page has, unless it has nothing yet.
    if (!complete && applied !== null) return keepLast();
    const id = complete ? `${index.version}|${keys.join()}` : null;
    if (id === null || id !== applied) {
      sheet.replaceSync(parts.join("\n"));
      applied = id;
    }
    keepLast();
  }

  function keepLast() {
    const list = document.adoptedStyleSheets;
    if (list[list.length - 1] === sheet) return;
    document.adoptedStyleSheets = [...list.filter((s) => s !== sheet), sheet];
  }

  globalThis.__shellUserstyles = { refresh };
  refresh();

  // A page that resets adoptedStyleSheets would drop ours.
  document.addEventListener("DOMContentLoaded", keepLast, { once: true });
  addEventListener("load", keepLast, { once: true });
  // A rebuild (new palette) reaches a tab that was in the background when it's shown again.
  document.addEventListener("visibilitychange", () => document.visibilityState === "visible" && refresh());
  // Same document, new URL (single-page apps), from background.js.
  chrome.runtime.onMessage.addListener((msg) => void (msg?.type === "refresh" && refresh()));
})();
