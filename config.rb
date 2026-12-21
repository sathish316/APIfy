require 'sinatra/base'

class Apify < Sinatra::Base
  configure do
    enable :sessions
    set :session_secret, ENV.fetch('SESSION_SECRET') { SecureRandom.hex(64) }
  end

  use Rack::MethodOverride

  set :root, File.dirname(__FILE__)

  # The views were written for Haml 3, which did not escape `=` output.
  # `&=` still escapes where the views ask for it.
  set :haml, escape_html: false

  # Stylesheets and scripts are built into public/ by `npm run build`
  # (see package.json), so Sinatra serves them as static files.

  # Mongoid Heroku and Local config
  configure do
    Mongoid.configure do |config|
      uri = ENV['MONGODB_URI'] || ENV['MONGOLAB_URI'] || 'mongodb://localhost:27017/apify'
      config.clients.default = { uri: uri }
    end
    Mongoid.logger.level = Logger::WARN
    Mongo::Logger.logger.level = Logger::WARN
  end

  # NewRelic config
  configure :production do
    require 'newrelic_rpm'
  end

  # Error config
  not_found do
    haml :'404'
  end

  error 500..510 do
    haml :'500'
  end
end
