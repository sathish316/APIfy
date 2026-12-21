// Entry point bundled into public/build/app.js by `npm run build:js`.
import $ from './jquery-global.ts';
import 'bootstrap';
import 'code-prettify/src/prettify.js';
import './globals.ts';
import './selector-finder.ts';
import { initApp } from './app.ts';
import { initPreview } from './preview.ts';
import { initSearch } from './search.ts';

$(() => {
  initApp();
  initPreview();
  initSearch();
});
