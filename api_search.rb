require 'sinatra/base'

class Apify < Sinatra::Base
  get '/api_search.json' do
    content_type :json
    query = params[:query].to_s
    resources = Resource.collection
                        .find(name: /#{Regexp.escape(query)}/i)
                        .projection(name: 1)
    results = resources.map do |resource|
      { name: resource['name'], url: "#{request.base_url}/resources/#{resource['_id']}" }
    end
    results.to_json
  end
end
