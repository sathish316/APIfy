class Apify < Sinatra::Base
  helpers do
    def capitalize(str)
      str.capitalize
    end
  end
  helpers ::Sinatra::Jsonp
  register ::Sinatra::Partial
end
