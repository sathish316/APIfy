require 'sinatra/base'

class Apify < Sinatra::Base

  get '/api_search.json' do
    content_type :json
    query = Regexp.escape(params[:query].to_s)
    resources = Resource.where(name: /#{query}/i).only(:id, :name)
    results = resources.map {|resource| {name: resource.name, url: "#{request.base_url}/resources/#{resource.id}"}}
    results.to_json
  end

end
