require 'sinatra/base'

class Apify < Sinatra::Base
  get '/api/:resource.json' do
    jsonp_or_json find_resource.all(url_params)
  end

  get '/api/:resource/:id.json' do
    jsonp_or_json find_record
  end

  private

  def find_resource
    resource = Resource.where(api_path: params[:resource]).first
    raise Sinatra::NotFound unless resource
    @charset = resource.charset || '.'
    resource
  end

  def find_record
    record = find_resource.find(params[:id])
    raise Sinatra::NotFound unless record
    record
  end

  # Query params that fill in the :name: placeholders of a resource's URL
  def url_params
    params.to_h.except('resource', 'id', 'callback', 'jscallback', 'jsonp', 'jsoncallback')
  end

  def jsonp_or_json(result)
    params[:callback] ? jsonp(result) : json(result)
  end

  def json(result)
    content_type :json, charset: @charset
    result.to_json
  end
end
