// Page behaviour shared by every page: API test buttons, help sidebar,
// keyboard shortcuts for the cheatsheets, the AJAX spinner and QR codes.
import $ from './jquery-global.ts';
import { Modal } from 'bootstrap';
import { Spinner, type SpinnerOptions } from 'spin.js';
import { bindAttributeButtons } from './attributes.ts';
import { qrCodeUrl, showHelp, showJson } from './helpers.ts';

const spinnerOpts: SpinnerOptions = {
  lines: 15, // The number of lines to draw
  length: 5, // The length of each line
  width: 3, // The line thickness
  radius: 8, // The radius of the inner circle
  rotate: 0, // The rotation offset
  color: '#000', // #rgb or #rrggbb
  speed: 1, // Rounds per second
  shadow: false, // Whether to render a shadow
  className: 'spinner', // The CSS class to assign to the spinner
  zIndex: 2e9, // The z-index
  top: '50%', // Top position relative to parent
  left: '50%', // Left position relative to parent
};

function openCheatsheet(modalId: string): void {
  const modal = document.getElementById(modalId);
  if (modal) Modal.getOrCreateInstance(modal).show();
}

function showQrCode(url: string): void {
  const modal = document.getElementById('qrcode-modal');
  if (!modal) return;
  const image = document.createElement('img');
  image.src = qrCodeUrl(url);
  image.width = 200;
  image.height = 200;
  image.alt = 'QR code for ' + url;
  $(modal).find('.qrcode-body').empty().append(image);
  Modal.getOrCreateInstance(modal).show();
}

export function initApp(): void {
  showHelp($('#help').val() as string | undefined);

  $('#test_index_api').on('click', function (this: HTMLElement) {
    let url = $(this).attr('data-url') ?? '';
    const queryParams = $('#query_params').val() as string | undefined;
    if (queryParams) {
      url += '?' + queryParams;
    }
    showJson(url, '#index_json_output');
  });

  $('#test_show_api').on('click', function (this: HTMLElement) {
    const url = ($(this).attr('data-url') ?? '').replace(':id', ($('#show_api_id').val() as string) ?? '');
    showJson(url, '#show_json_output');
  });

  bindAttributeButtons();

  $(document).on('keydown', (event) => {
    if (event.ctrlKey || event.metaKey) return;
    if ($(document.activeElement as Element).is('input')) return;
    const key = (event.key ?? '').toLowerCase();
    if (key === 'c') {
      openCheatsheet('css-modal');
    } else if (key === 'x') {
      openCheatsheet('xpath-modal');
    }
  });

  let spinner: Spinner | undefined;
  $.ajaxSetup({
    beforeSend() {
      const content = document.getElementById('app-content');
      if (content) spinner = new Spinner(spinnerOpts).spin(content);
    },
    complete() {
      spinner?.stop();
    },
  });

  window.PR?.prettyPrint();

  $('.openqrcode').on('click', function (this: HTMLElement, event) {
    showQrCode($(this).attr('href') ?? '');
    event.preventDefault();
  });
}
