require 'sinatra/base'
require 'sassc'

class Apify < Sinatra::Base
  set :root, File.dirname(__FILE__)
  set :public_folder, File.expand_path('public', __dir__)
  set :views, File.expand_path('views', __dir__)

  enable :sessions
  use Rack::MethodOverride

  # Render markdown pages (about, tutorials) inside the HAML layout.
  set :markdown, layout_engine: :haml, layout: :layout

  # The templates were written for Haml 3, which did NOT escape `=` output by
  # default (explicit escaping uses `&=`). Modern Haml escapes by default, so
  # disable it to preserve the original rendering semantics (partials, yields).
  set :haml, escape_html: false

  configure do
    # Compile SCSS sources to plain CSS once at boot. The legacy app relied on
    # Sass::Plugin::Rack (Sass 3.1) which no longer exists; we now compile with
    # SassC (libsass) into public/stylesheets/*.css, which Sinatra serves as
    # static files.
    sass_src = File.expand_path('public/stylesheets/sass', __dir__)
    css_dir = File.expand_path('public/stylesheets', __dir__)
    Dir[File.join(sass_src, '*.scss')].each do |scss_path|
      name = File.basename(scss_path, '.scss')
      css = SassC::Engine.new(
        File.read(scss_path),
        style: :compressed,
        load_paths: [sass_src]
      ).render
      File.write(File.join(css_dir, "#{name}.css"), css)
    rescue SassC::SyntaxError => e
      warn "Skipping #{name}.scss: #{e.message}"
    end
  end

  # MongoDB / Mongoid (driver 2.x + Mongoid 9). Connection string is taken
  # from MONGODB_URI / MONGOLAB_URI, defaulting to a local database.
  configure do
    mongo_uri = ENV['MONGODB_URI'] || ENV['MONGOLAB_URI'] || 'mongodb://localhost:27017/apify'
    Mongoid.configure do |config|
      config.clients.default = { uri: mongo_uri }
    end
  end

  # New Relic (optional, production only).
  configure :production do
    begin
      require 'newrelic_rpm'
    rescue LoadError
      warn 'newrelic_rpm not available; skipping APM instrumentation'
    end
  end

  # Error pages
  not_found do
    haml :'404'
  end

  error 500..510 do
    haml :'500'
  end
end
