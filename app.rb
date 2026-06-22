require 'rubygems'
require 'bundler/setup'

require 'sinatra/base'
require 'json'
require 'uri'
require 'net/http'

require 'active_support'
require 'active_support/inflector'
require 'active_support/core_ext/integer/time'

require 'mongoid'
require 'kaminari/mongoid'
require 'kramdown'

require './lib/scrapify'

require './models/expirable'
require './models/resource'
require './models/resource_count'
require './models/data_cache'
require './config'
require './helper'

require './api'
require './resource'
require './tutorial'
require './cheatsheet'
require './preview'
require './api_search'
require './apps'

class Apify < Sinatra::Base
  get '/' do
    redirect '/resources'
  end

  get '/about' do
    @current_page = 'about'
    markdown :about
  end
end
