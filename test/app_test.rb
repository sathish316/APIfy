require_relative 'test_helper'

class AppTest < Minitest::Test
  include Rack::Test::Methods
  include Stubs

  def app
    Apify
  end

  def resource(attrs = {})
    Resource.new({
      name: 'imdb_top', description: 'Top movies', html: 'http://example.com/top',
      api_path: 'imdb_top', key: 'rank',
      dom_attributes: { 'rank' => { 'css' => 'td.rank' }, 'title' => { 'xpath' => '//td[2]' } }
    }.merge(attrs))
  end

  def error_of(response)
    last_request.env['sinatra.error']
  end

  def assert_page(path, includes = nil)
    get path
    assert_equal 200, last_response.status, "#{path}: #{error_of(last_response)&.full_message}"
    assert_includes last_response.body, includes if includes
  end

  def test_root_redirects_to_listing
    get '/'
    assert_equal 302, last_response.status
    assert_match %r{/resources\z}, last_response.location
  end

  def test_static_pages_render_with_new_assets
    assert_page '/about', 'About'
    assert_includes last_response.body, '/build/app.js'
    assert_includes last_response.body, '/build/vendor.css'
    assert_includes last_response.body, 'navbar-expand-lg'
    assert_page '/tutorial/create', 'Create'
    assert_page '/tutorial/use', 'prettyprint'
    assert_page '/apps', 'card-img-top'
    assert_page '/cheatsheets/css', 'CSS Selectors'
    assert_page '/cheatsheets/xpath', 'XPATH Selectors'
  end

  def test_unknown_page_is_404
    get '/no-such-page'
    assert_equal 404, last_response.status
    assert_includes last_response.body, 'API Not Found'
  end

  def test_new_resource_form
    assert_page '/resources/new', 'Create API'
    assert_includes last_response.body, 'attribute_row_template'
    assert_includes last_response.body, 'id="resource_api_path"'
  end

  def test_listing_page
    page = FakePage.new([resource, resource(name: 'hn', api_path: 'hn')])
    stub_method(Resource, :page, ->(*) { page }) do
      stub_method(ResourceCount, :counts, -> { Hash.new(0).merge('I' => 1, 'H' => 1) }) do
        assert_page '/resources?catalog=I', 'imdb_top'
        assert_includes last_response.body, '/api/hn.json'
        assert_includes last_response.body, 'page-item'
      end
    end
  end

  def test_show_and_edit_pages
    r = resource
    stub_method(Resource, :find, ->(*) { r }) do
      assert_page "/resources/#{r.id}", 'imdb_top API'
      assert_includes last_response.body, 'test_show_api'
      assert_page "/resources/#{r.id}/edit", 'Modify imdb_top'
      assert_includes last_response.body, 'value="td.rank"'
    end
  end

  def test_show_page_for_dynamic_url_has_query_params_and_no_show_api
    r = resource(html: 'http://example.com/:username:/list')
    stub_method(Resource, :find, ->(*) { r }) do
      assert_page "/resources/#{r.id}", 'query_params'
      assert_includes last_response.body, 'username=jack'
      refute last_response.body.include?('test_show_api'), 'dynamic APIs have no Show API'
    end
  end

  def test_locked_resource_cannot_be_edited
    r = resource(locked: true)
    stub_method(Resource, :find, ->(*) { r }) do
      assert_page "/resources/#{r.id}/edit", 'locked'
      refute last_response.body.include?('name="resource[dom_attributes][name][0]"'), 'locked rows should not be editable'
      refute last_response.body.include?('value="Update"'), 'locked API should have no Update button'
    end
  end

  def test_create_with_invalid_attributes_shows_errors
    params = { resource: { name: 'bad name', html: '', api_path: 'books', key: 'id',
                           dom_attributes: { name: { '0' => 'title' }, selector: { '0' => '' }, selector_type: { '0' => 'css' } } } }
    without_uniqueness_checks do
      post '/resources', params
    end
    assert_equal 200, last_response.status, error_of(last_response)&.full_message
    assert_includes last_response.body, 'is-invalid'
    assert_includes last_response.body, 'is invalid'
    assert_includes last_response.body, "can&#39;t be empty"
  end

  def test_index_api_returns_scraped_json
    r = resource
    stub_method(r, :all, ->(*) { [{ 'rank' => '1', 'title' => 'Shawshank' }] }) do
      stub_method(Resource, :where, ->(*) { [r] }) do
        get '/api/imdb_top.json'
        assert_equal 200, last_response.status
        assert_equal [{ 'rank' => '1', 'title' => 'Shawshank' }], JSON.parse(last_response.body)
        assert_match %r{application/json}, last_response.content_type

        get '/api/imdb_top.json', callback: 'cb'
        assert_equal 'cb([{"rank":"1","title":"Shawshank"}])', last_response.body
        assert_match %r{javascript}, last_response.content_type
      end
    end
  end

  def test_show_api_finds_record_by_key
    r = resource
    stub_method(r, :all, ->(*) { [{ 'rank' => '1' }, { 'rank' => '2', 'title' => 'Godfather' }] }) do
      stub_method(Resource, :where, ->(*) { [r] }) do
        get '/api/imdb_top/2.json'
        assert_equal({ 'rank' => '2', 'title' => 'Godfather' }, JSON.parse(last_response.body))
        get '/api/imdb_top/9.json'
        assert_equal 404, last_response.status
      end
    end
  end

  def test_unknown_api_is_404
    stub_method(Resource, :where, ->(*) { [] }) do
      get '/api/nothing.json'
      assert_equal 404, last_response.status
    end
  end

  def test_api_search
    found = [resource]
    criteria = Object.new
    criteria.define_singleton_method(:only) { |*| found }
    query = nil
    stub_method(Resource, :where, ->(cond) { query = cond[:name]; criteria }) do
      get '/api_search.json', query: 'imdb.'
    end
    assert_equal [{ 'name' => 'imdb_top', 'url' => "http://example.org/resources/#{found.first.id}" }], JSON.parse(last_response.body)
    assert_equal(/imdb\./i, query)
  end

  private

  def without_uniqueness_checks(&block)
    validator = Mongoid::Validatable::UniquenessValidator
    original = validator.instance_method(:validate_each)
    silence_warnings { validator.define_method(:validate_each) { |*| nil } }
    block.call
  ensure
    silence_warnings { validator.define_method(:validate_each, original) }
  end
end
