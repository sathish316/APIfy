// Rows of the "DOM Attributes" table on the create and edit API forms.
import $ from './jquery-global.ts';

export function addAttributeRow(name?: string, selector?: string, selectorType?: string): void {
  const row = $('.attribute_row_template').clone()
    .removeClass('attribute_row_template')
    .addClass('attribute_row')
    .show();
  const count = $('.attribute_rows tr.attribute_row').length;
  row.html((row.html() ?? '').replace(/:number/g, String(count)));
  row.find('input.name').val(name ?? '');
  row.find('input.selector').val(selector ?? '');
  if (selectorType) row.find('select.selector_type').val(selectorType);
  $('.attribute_rows').append(row);
}

export function bindAttributeButtons(): void {
  $('.add_attribute_btn').on('click', (event) => {
    addAttributeRow();
    event.preventDefault();
  });

  $(document).on('click', '.remove_attribute_btn', function (this: HTMLElement, event) {
    $(this).closest('tr').remove();
    event.preventDefault();
  });
}
