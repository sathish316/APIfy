// Builds XPath and CSS selectors for an element that was clicked in the
// preview, and adds them to jQuery as $(el).getXPath() / $(el).getCSSPath().
import $ from './jquery-global.ts';

declare global {
  interface JQuery {
    getXPath(path?: string[]): string[];
    getCSSPath(path?: string): string;
  }
}

const HIGHLIGHT_CLASSES = /\s*firefly-(css|xpath)-highlight/g;

function classNameOf(node: Node): string {
  if (node.nodeType !== Node.ELEMENT_NODE) return '';
  const className = (node as Element).getAttribute('class');
  return className ?? '';
}

function xpathAttributeConditions(id: string, klass: string, position: string): string {
  const attrs = [id, klass, position].filter((attr) => attr.length > 0);
  return attrs.length > 0 ? '[' + attrs.join(' and ') + ']' : '';
}

// Position of a leaf node among siblings with the same tag name, or null
// when it is the only one.
function siblingPosition(node: Node): number | null {
  if (node.previousSibling) {
    let count = 1;
    for (let sibling: Node | null = node.previousSibling; sibling; sibling = sibling.previousSibling) {
      if (sibling.nodeType === Node.ELEMENT_NODE && sibling.nodeName === node.nodeName) count++;
    }
    return count === 1 ? null : count;
  }
  if (node.nextSibling) {
    // Same result as the original plugin: a first child that has siblings
    // gets position 1 when it is an element.
    const sibling = node.nextSibling;
    const sameTag = sibling.nodeType === Node.ELEMENT_NODE && sibling.nodeName === node.nodeName;
    return sameTag || node.nodeType === Node.ELEMENT_NODE ? 1 : null;
  }
  return null;
}

export function getXPath(node: Node, path?: string[]): string[] {
  const leafNode = path === undefined;
  let steps = path ?? [];
  if (node.parentNode) {
    steps = getXPath(node.parentNode, steps);
  }

  const count = leafNode ? siblingPosition(node) : null;

  if (node.nodeType === Node.ELEMENT_NODE) {
    const element = node as Element;
    const id = element.id ? "@id='" + element.id + "'" : '';
    const className = classNameOf(node);
    const klass = className ? "starts-with(@class,'" + className.replace(HIGHLIGHT_CLASSES, '') + "')" : '';
    const position = count !== null && count > 0 ? 'position() = ' + count : '';
    steps.push(node.nodeName.toLowerCase() + xpathAttributeConditions(id, klass, position));
  }
  return steps;
}

/*
  Based on jQuery-GetPath v0.01, by Dave Cardwell. (2007-04-27)
  http://davecardwell.co.uk/javascript/jquery/plugins/jquery-getpath/
  Copyright (c)2007 Dave Cardwell. All rights reserved.
  Released under the MIT License.

  Modified to support nth-child selector
*/
export function getCSSPath(element: JQuery, path?: string): string {
  const leafNode = path === undefined;
  const suffix = path ?? '';

  // If this element is <html> we've reached the end of the path.
  if (element.is('html')) return 'html' + suffix;

  let current = element.get(0)!.nodeName.toLowerCase();

  const id = element.attr('id');
  if (id !== undefined) current += '#' + id;

  const className = element.attr('class');
  if (className !== undefined) {
    const classes = className.replace(HIGHLIGHT_CLASSES, '').split(/[\s\n]+/).join('.');
    if (classes.length > 0) current += '.' + classes;
  }

  const parent = element.parent();
  const siblings = parent.children();
  if (siblings.length > 1 && leafNode) {
    const index = siblings.index(element) + 1;
    if (index > 1) current += ':nth-child(' + index + ')';
  }

  return getCSSPath(parent, ' > ' + current + suffix);
}

$.fn.extend({
  getXPath(this: JQuery, path?: string[]): string[] {
    return getXPath(this[0]!, path);
  },
  getCSSPath(this: JQuery, path?: string): string {
    return getCSSPath(this, path);
  },
});
