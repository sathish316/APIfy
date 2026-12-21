import { test, before } from 'node:test';
import assert from 'node:assert/strict';
import { setupDom, setBody } from './dom.ts';

setupDom();
const { default: $ } = await import('../../src/javascripts/jquery-global.ts');
const { getXPath, getCSSPath } = await import('../../src/javascripts/selector-finder.ts');
const { addAttributeRow } = await import('../../src/javascripts/attributes.ts');
const { renderResults } = await import('../../src/javascripts/search.ts');
const { qrCodeUrl, showHelp } = await import('../../src/javascripts/helpers.ts');

before(() => {
  assert.equal(window.jQuery, $, 'jQuery is exposed for inline scripts');
});

test('jQuery is the latest major version', () => {
  assert.match($.fn.jquery, /^4\./);
});

test('getXPath builds a path with ids, classes and positions', () => {
  setBody('<div id="main"><table class="books firefly-css-highlight"><tr><td>a</td><td class="isbn">b</td></tr></table></div>');
  const cell = document.querySelector('td.isbn')!;
  const path = '//' + getXPath(cell).join('/');
  assert.equal(path, "//html/body/div[@id='main']/table[starts-with(@class,'books')]/tbody/tr/td[starts-with(@class,'isbn') and position() = 2]");
  // The plugin form used by the preview gives the same result.
  assert.deepEqual($(cell).getXPath(), getXPath(cell));
  // The generated XPath finds the element again.
  const found = document.evaluate(path, document, null, XPathResult.FIRST_ORDERED_NODE_TYPE, null).singleNodeValue;
  assert.equal(found, cell);
});

test('getXPath gives the first of several siblings position 1', () => {
  setBody('<ul><li>one</li><li>two</li></ul>');
  assert.deepEqual(getXPath(document.querySelector('li')!).slice(-1), ['li[position() = 1]']);
});

test('getCSSPath builds a child selector with nth-child', () => {
  setBody('<div id="main"><ul class="list firefly-xpath-highlight"><li>one</li><li class="b c">two</li></ul></div>');
  const item = $('li.b');
  const css = getCSSPath(item);
  assert.equal(css, 'html > body > div#main > ul.list > li.b.c:nth-child(2)');
  assert.equal(item.getCSSPath(), css);
  assert.equal(document.querySelector(css), item[0]);
});

test('addAttributeRow numbers new rows and fills them in', () => {
  setBody(`
    <table><tbody class="attribute_rows"></tbody></table>
    <table><tbody><tr class="attribute_row_template" style="display:none">
      <td><input class="name" name="resource[dom_attributes][name][:number]"></td>
      <td><input class="selector" name="resource[dom_attributes][selector][:number]"></td>
      <td><select class="selector_type" name="resource[dom_attributes][selector_type][:number]"><option>css</option><option>xpath</option></select></td>
    </tr></tbody></table>`);
  addAttributeRow('title', '//td[2]', 'xpath');
  addAttributeRow();
  const rows = document.querySelectorAll('.attribute_rows tr.attribute_row');
  assert.equal(rows.length, 2);
  const first = rows[0] as HTMLTableRowElement;
  assert.equal(first.querySelector<HTMLInputElement>('input.name')!.name, 'resource[dom_attributes][name][0]');
  assert.equal(first.querySelector<HTMLInputElement>('input.name')!.value, 'title');
  assert.equal(first.querySelector<HTMLInputElement>('input.selector')!.value, '//td[2]');
  assert.equal(first.querySelector<HTMLSelectElement>('select')!.value, 'xpath');
  assert.equal(rows[1]!.querySelector<HTMLInputElement>('input.name')!.name, 'resource[dom_attributes][name][1]');
  assert.equal(document.querySelectorAll('.attribute_row_template').length, 1);
});

test('renderResults shows up to 8 matches with the query in bold, as text', () => {
  setBody('<ul class="dropdown-menu"></ul>');
  const menu = document.querySelector<HTMLElement>('.dropdown-menu')!;
  const results = Array.from({ length: 10 }, (_, i) => ({ name: `imdb_${i}<b>`, url: `/resources/${i}` }));
  renderResults(menu, results, 'IMDB');
  assert.equal(menu.querySelectorAll('a.dropdown-item').length, 8);
  const first = menu.querySelector('a')!;
  assert.equal(first.getAttribute('href'), '/resources/0');
  assert.equal(first.querySelector('strong')!.textContent, 'imdb');
  assert.equal(first.textContent, 'imdb_0<b>');
  assert.ok(menu.classList.contains('show'));
  renderResults(menu, [], 'imdb');
  assert.ok(!menu.classList.contains('show'));
});

test('showHelp shows only the requested help sections', () => {
  setBody('<div class="help-sidebar help-a">a</div><div class="help-sidebar help-b">b</div>');
  showHelp('.help-b');
  assert.equal($('.help-a').css('display'), 'none');
  assert.notEqual($('.help-b').css('display'), 'none');
});

test('qrCodeUrl encodes the app URL', () => {
  assert.equal(qrCodeUrl('http://example.com/a b'), 'https://chart.apis.google.com/chart?chs=200x200&cht=qr&chl=http://example.com/a%20b');
});
