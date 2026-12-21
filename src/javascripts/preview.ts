// "Preview" of the page an API scrapes: the page opens in a full-screen
// dialog, and clicking an element fills in its CSS and XPath selectors.
import $ from './jquery-global.ts';
import { Modal, Tooltip } from 'bootstrap';
import { addAttributeRow } from './attributes.ts';
import { track } from './globals.ts';
import './selector-finder.ts';

const SELECTORS = '#preview-modal .content-selectors';

function previewFrame(): HTMLIFrameElement | null {
  return document.querySelector<HTMLIFrameElement>('#preview-modal iframe');
}

function frameDocument(): Document | null {
  return previewFrame()?.contentDocument ?? null;
}

function selectorValue(name: 'css' | 'xpath'): string {
  return ($(`${SELECTORS} .firefly-${name}-selector`).val() as string | undefined) ?? '';
}

function logSelectors(doc: Document): void {
  const elements = $(doc).find('*');
  elements.off('click');
  elements.on('click', function (this: Element, event) {
    // XPath selector
    const xpath = '//' + $(this).getXPath().join('/');
    $(`${SELECTORS} .firefly-xpath-selector`).val(xpath);
    updateXPathCount();

    // CSS Selector
    const css = $(this).getCSSPath();
    $(`${SELECTORS} .firefly-css-selector`).val(css);
    updateCssCount();

    highlight();
    event.stopPropagation();
    event.preventDefault();
    return false;
  });
}

function bindTooltip(doc: Document): void {
  $(doc).find('th,td,ul,li,a,dt,dd,div,span').each(function (this: Element) {
    const tag = 'Tag: ' + this.tagName;
    const cssClass = 'Class: ' + ($(this).attr('class') || '-');
    const id = 'Id:' + ($(this).attr('id') || '-');
    $(this).attr('title', tag + '\n' + cssClass + '\n' + id);
  });
}

function updateXPathCount(): void {
  const doc = frameDocument();
  if (!doc) return;
  let count: number | string = 0;
  try {
    count = doc.evaluate('count(' + selectorValue('xpath') + ')', doc, null, XPathResult.ANY_TYPE, null).numberValue;
  } catch {
    count = 0;
  }
  $('.firefly-xpath-count').html(String(count));
}

function updateCssCount(): void {
  const doc = frameDocument();
  if (!doc) return;
  let count = 0;
  try {
    count = $(doc).find(selectorValue('css')).length;
  } catch {
    count = 0;
  }
  $(`${SELECTORS} .firefly-css-count`).html(String(count));
}

function highlight(): void {
  addStyles();
  highlightXPath();
  highlightCss();
}

function addStyles(): void {
  const doc = frameDocument();
  if (!doc) return;
  const head = $(doc).find('head');
  head.find('#firefly-xpath-styles').remove();
  $('<style type="text/css" id="firefly-xpath-styles">.firefly-xpath-highlight { outline: 2px solid #FF0000 !important;}</style>').appendTo(head);
  head.find('#firefly-css-styles').remove();
  $('<style type="text/css" id="firefly-css-styles">.firefly-css-highlight { background-color: #99FFCC;}</style>').appendTo(head);
}

function highlightCss(): void {
  const doc = frameDocument();
  if (!doc) return;
  $(doc).find('.firefly-css-highlight').removeClass('firefly-css-highlight');
  try {
    $(doc).find(selectorValue('css')).addClass('firefly-css-highlight');
  } catch (e) {
    console.log('Invalid CSS selector ' + e);
  }
}

function highlightXPath(): void {
  const doc = frameDocument();
  if (!doc) return;
  $(doc).find('.firefly-xpath-highlight').removeClass('firefly-xpath-highlight');
  const nodes: Node[] = [];
  try {
    const iterator = doc.evaluate(selectorValue('xpath'), doc, null, XPathResult.ANY_TYPE, null);
    for (let node = iterator.iterateNext(); node; node = iterator.iterateNext()) {
      nodes.push(node);
    }
  } catch (e) {
    console.log('Error: Document tree modified during iteration ' + e);
  }
  for (const node of nodes) {
    if (node instanceof doc.defaultView!.Element) node.classList.add('firefly-xpath-highlight');
  }
}

function onEnter(input: string, refresh: () => void): void {
  $(`${SELECTORS} ${input}`).on('keypress', (event) => {
    if (event.key === 'Enter') {
      refresh();
      return false;
    }
    return true;
  });
}

function bindSelectorToUpdateCount(): void {
  onEnter('.firefly-xpath-selector', () => { updateXPathCount(); highlightXPath(); });
  onEnter('.firefly-css-selector', () => { updateCssCount(); highlightCss(); });
}

function bindAddButtons(): void {
  for (const type of ['css', 'xpath'] as const) {
    $(`${SELECTORS} .add-${type}-selector`).on('click', (event) => {
      const attributeName = $(`${SELECTORS} .${type}-attribute-name`).val() as string;
      addAttributeRow(attributeName, selectorValue(type), type);
      $(`${SELECTORS} .${type}-attribute-name`).val('');
      event.preventDefault();
    });
  }
}

function openPreview(previewUrl: string): void {
  const modal = document.getElementById('preview-modal');
  if (!modal) return;
  const body = $(modal).find('.preview-body').empty();
  const selectors = $('.content-selectors-template').clone()
    .removeClass('content-selectors-template')
    .addClass('content-selectors')
    .show();
  const iframe = $('<iframe class="preview-frame" title="Page preview"></iframe>');
  body.append(selectors, iframe);
  bindSelectorToUpdateCount();
  bindAddButtons();
  iframe.on('load', () => {
    const doc = frameDocument();
    if (!doc) return;
    logSelectors(doc);
    bindTooltip(doc);
  });
  iframe.attr('src', previewUrl);
  Modal.getOrCreateInstance(modal).show();
}

export function initPreview(): void {
  const previewButton = document.getElementById('preview_page');
  if (!previewButton) return;

  $(previewButton).on('click', (event) => {
    event.preventDefault();
    track('Preview');
    const url = ($('#resource_html').val() as string | undefined) || $('#resource_html').text();
    if (url) {
      openPreview('/preview?url=' + url);
    }
  });

  const placement = ($('#preview-tooltip').val() as Tooltip.PopoverPlacement | undefined) ?? 'right';
  const tooltip = Tooltip.getOrCreateInstance(previewButton, { placement });
  if (!$('#resource_html').hasClass('is-invalid')) tooltip.show();

  $('#resource_html').on('propertychange keyup input paste', function (this: HTMLInputElement) {
    $(previewButton).toggleClass('disabled', ($(this).val() as string).length === 0);
  });
}
