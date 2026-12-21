// Exposes jQuery as window.$ / window.jQuery for inline scripts in the views.
// Imported first by main.ts so that every later module sees it.
import $ from 'jquery';

window.jQuery = $;
window.$ = $;

export default $;
