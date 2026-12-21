// Sets up a browser-like global environment with jsdom, so the front-end
// modules can be imported and tested under `node --test`.
import { JSDOM } from 'jsdom';

export function setupDom(html = '<!DOCTYPE html><html><head></head><body></body></html>'): JSDOM {
  const dom = new JSDOM(html, { url: 'http://localhost/' });
  const globals = globalThis as Record<string, unknown>;
  const { window } = dom;
  globals.window = window;
  globals.document = window.document;
  globals.Node = window.Node;
  globals.Element = window.Element;
  globals.HTMLElement = window.HTMLElement;
  globals.XPathResult = window.XPathResult;
  Object.defineProperty(globalThis, 'navigator', { value: window.navigator, configurable: true });
  return dom;
}

export function setBody(html: string): void {
  document.body.innerHTML = html;
}
