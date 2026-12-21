require_relative 'test_helper'

class ResourceTest < Minitest::Test
  include Stubs

  HTML = <<~HTML
    <html><body><table>
      <tr><td class="rank">1</td><td>The Shawshank Redemption</td><td><a href="/a">A</a><a href="/b">B</a></td></tr>
      <tr><td class="rank">2</td><td>The Godfather</td><td><a href="/c">C</a></td></tr>
    </table></body></html>
  HTML

  def build(attrs = {})
    Resource.new({ name: 'movies', html: 'http://example.com', api_path: 'movies', key: 'rank',
                   dom_attributes: { 'rank' => { 'css' => 'td.rank' } } }.merge(attrs))
  end

  def test_url_attributes
    r = build(html: 'http://example.com/:username:/list/:page:')
    assert r.dynamic_url?
    assert_equal %w[username page], r.url_attributes
    assert_equal 'username=jack&page=foo', r.example_url_attributes
    refute build.dynamic_url?
  end

  def test_scrapes_records_with_css_xpath_and_child_selectors
    site = FakeSite.new(HTML)
    r = build(html: site.url, dom_attributes: {
      'rank' => { 'css' => 'td.rank' },
      'title' => { 'xpath' => '//tr/td[2]' },
      'links' => { 'xpath' => '//tr|a/@href' }
    })
    r.send(:default_expire_attributes) # set by before_create when saved
    stub_method(r, :save, ->(*) { true }) do
      records = r.all
      assert_equal 2, records.size
      assert_equal({ 'rank' => '1', 'title' => 'The Shawshank Redemption', 'links' => ['/a', '/b'] }, records.first)
      assert_equal 'The Godfather', r.find('2')['title']
    end
  ensure
    site&.stop
  end

  def test_name_format_validation
    r = build(name: "bad\nname")
    r.send(:run_callbacks, :validate) rescue nil
    r.errors.clear
    Resource.validators_on(:name).grep(ActiveModel::Validations::FormatValidator).each { |v| v.validate(r) }
    assert_includes r.errors[:name], 'is invalid'
  end

  def test_dom_attribute_validation
    r = build(dom_attributes: { 'bad name' => { 'css' => '' } })
    r.send(:validate_dom_attributes)
    assert_includes r.errors[:'dom_attributes[0][name]'], 'is invalid'
    assert_includes r.errors[:'dom_attributes[0][selector]'], "can't be empty"
  end
end
