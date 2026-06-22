source 'https://rubygems.org'

ruby '>= 3.2'

# Web framework
gem 'sinatra', '~> 4.1'
gem 'rackup', '~> 2.2'
gem 'puma', '~> 6.6'

# Templating / markup
gem 'haml', '~> 6.3'
gem 'erubi', '~> 1.13'
gem 'kramdown', '~> 2.5'

# Data store
gem 'mongoid', '~> 9.0'

# Pagination (Mongoid integration); view helper is implemented locally
gem 'kaminari-core', '~> 1.2'
gem 'kaminari-mongoid', '~> 1.0'

# Scraping
gem 'nokogiri', '~> 1.18'

# Stylesheets (SCSS -> CSS compilation)
gem 'sassc', '~> 2.4'

# JSON (default gem, pinned for clarity)
gem 'json', '~> 2.7'

group :production do
  gem 'newrelic_rpm', '~> 9.0'
end
