// Small page helpers, kept apart from Bootstrap so they are easy to test.
import $ from './jquery-global.ts';

export function showJson(url: string, element: string): void {
  $.get(url)
    .done((data: unknown) => {
      $(element).text(JSON.stringify(data, undefined, 2));
    })
    .fail((_xhr, _status, error: string) => {
      $(element).text('API call failed: ' + error);
    });
}

export function showHelp(helpContent?: string): void {
  $('.help-sidebar').hide();
  if (helpContent) {
    $(helpContent).show();
  }
}

export function qrCodeUrl(url: string): string {
  return 'https://chart.apis.google.com/chart?chs=200x200&cht=qr&chl=' + encodeURI(url);
}
