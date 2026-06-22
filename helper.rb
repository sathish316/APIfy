require 'uri'

class Apify < Sinatra::Base
  helpers do
    def capitalize(str)
      str.capitalize
    end

    # Minimal replacement for the (unmaintained) sinatra-partial gem.
    # Renders views/<name>.<engine> without a layout. The template name is
    # used verbatim (Rails-style leading underscores are part of the name),
    # matching sinatra-partial's default `partial_underscores = false`.
    def partial(template, options = {})
      options = options.merge(layout: false)
      engine = options.delete(:template_engine) || :haml
      send(engine, template.to_sym, options)
    end

    # Minimal replacement for the sinatra-jsonp gem. Wraps an already-encoded
    # JSON string (or any object) in the requested JSONP callback.
    def jsonp(data)
      data = data.to_json unless data.is_a?(String)
      callback = params[:callback]
      if callback && !callback.empty?
        content_type :js
        "#{callback}(#{data})"
      else
        content_type :json
        data
      end
    end

    # Minimal Bootstrap-style pager for a Kaminari (Mongoid) page scope,
    # replacing the unmaintained kaminari-sinatra view helper.
    def paginate(scope)
      return '' unless scope.respond_to?(:total_pages)

      total = scope.total_pages
      return '' if total <= 1

      current = scope.current_page
      html = +'<div class="pagination"><ul>'
      html << pagination_item('«', current - 1, disabled: scope.first_page?)
      (1..total).each do |page_number|
        html << pagination_item(page_number, page_number, active: page_number == current)
      end
      html << pagination_item('»', current + 1, disabled: scope.last_page?)
      html << '</ul></div>'
      html
    end

    private

    def pagination_item(label, page_number, active: false, disabled: false)
      return %(<li class="active"><a href="#">#{label}</a></li>) if active
      return %(<li class="disabled"><a href="#">#{label}</a></li>) if disabled

      %(<li><a href="#{pagination_url(page_number)}">#{label}</a></li>)
    end

    def pagination_url(page_number)
      query = request.params.reject { |k, _| %w[captures splat].include?(k) }
      query = query.merge('page' => page_number)
      "#{request.path}?#{URI.encode_www_form(query)}"
    end
  end
end
