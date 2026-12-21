require 'bundler/setup'
require 'securerandom'
require 'logger'
require 'sinatra/base'
require 'active_support'
require 'active_support/core_ext'
require 'active_support/inflector'
require 'scrapify'
require 'mongoid'
require 'json'
require 'sinatra/partial'
require 'sinatra/jsonp'
require 'uri'
require 'net/http'
require 'haml'
require 'kaminari/core'
require 'kaminari/mongoid'
require 'rdiscount'

require_relative 'models/expirable'
require_relative 'models/resource'
require_relative 'models/resource_count'
require_relative 'models/data_cache'
require_relative 'config'
require_relative 'helper'

require_relative 'api'
require_relative 'resource'
require_relative 'tutorial'
require_relative 'cheatsheet'
require_relative 'preview'
require_relative 'api_search'
require_relative 'apps'

class Apify < Sinatra::Base
  get '/' do
    redirect '/resources'
  end

  get '/about' do
    @current_page = 'about'
    markdown :about
  end
end
