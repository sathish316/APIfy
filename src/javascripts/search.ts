// "Search API" box in the navbar: suggests APIs by name as you type and
// opens the one you pick.
import $ from './jquery-global.ts';
import { track } from './globals.ts';

export interface ApiSearchResult {
  name: string;
  url: string;
}

const MAX_RESULTS = 8;

// Renders results as dropdown items, with the matched text in bold.
export function renderResults(menu: HTMLElement, results: ApiSearchResult[], query: string): void {
  menu.replaceChildren();
  const lowerQuery = query.toLowerCase();
  for (const result of results.slice(0, MAX_RESULTS)) {
    const link = document.createElement('a');
    link.className = 'dropdown-item';
    link.href = result.url;
    const start = result.name.toLowerCase().indexOf(lowerQuery);
    if (query && start >= 0) {
      const strong = document.createElement('strong');
      strong.textContent = result.name.slice(start, start + query.length);
      link.append(result.name.slice(0, start), strong, result.name.slice(start + query.length));
    } else {
      link.textContent = result.name;
    }
    const item = document.createElement('li');
    item.append(link);
    menu.append(item);
  }
  menu.classList.toggle('show', menu.children.length > 0);
}

function moveActive(menu: HTMLElement, step: number): void {
  const links = Array.from(menu.querySelectorAll<HTMLAnchorElement>('a.dropdown-item'));
  if (links.length === 0) return;
  const current = links.findIndex((link) => link.classList.contains('active'));
  links[current]?.classList.remove('active');
  const next = current < 0 ? (step > 0 ? 0 : links.length - 1) : (current + step + links.length) % links.length;
  links[next]!.classList.add('active');
}

export function initSearch(): void {
  const input = document.getElementById('search-api') as HTMLInputElement | null;
  const menu = input?.parentElement?.querySelector<HTMLElement>('.search-results');
  if (!input || !menu) return;

  let searchInProgress = false;

  $(input).on('input', () => {
    const query = input.value;
    if (query.length <= 2) {
      renderResults(menu, [], query);
      return;
    }
    if (searchInProgress) return;
    track('Search');
    searchInProgress = true;
    $.get('/api_search.json', { query })
      .done((data: ApiSearchResult[]) => renderResults(menu, data, input.value))
      .always(() => { searchInProgress = false; });
  });

  $(input).on('keydown', (event) => {
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      moveActive(menu, event.key === 'ArrowDown' ? 1 : -1);
      event.preventDefault();
    } else if (event.key === 'Escape') {
      renderResults(menu, [], '');
    } else if (event.key === 'Enter') {
      // The search box never submits; Enter opens the highlighted API.
      event.preventDefault();
      const active = menu.querySelector<HTMLAnchorElement>('a.dropdown-item.active')
        ?? menu.querySelector<HTMLAnchorElement>('a.dropdown-item');
      if (active && menu.classList.contains('show')) window.location.href = active.href;
    }
  });

  $(input).on('blur', () => {
    // Let a click on a result land before the list closes.
    setTimeout(() => menu.classList.remove('show'), 200);
  });
}
