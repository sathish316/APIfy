# AGENTS

APIfy turns any website into a JSON API by scraping it with user-defined CSS/XPath
rules stored in MongoDB. See `README.md` for the product overview.

## Stack (modernized)

- Ruby >= 3.2 (`.ruby-version` pins 3.2.3)
- Sinatra 4 (modular `Apify < Sinatra::Base`), Rack 3, Puma
- Mongoid 9 + MongoDB Ruby driver 2.x (MongoDB server)
- Haml 6, Kramdown (markdown), SassC (SCSS -> CSS at boot)
- Nokogiri (scraping)
- Kaminari (kaminari-core + kaminari-mongoid) for pagination

The legacy 2012-era gems (`therubyracer`/`libv8`, Padrino, `sinatra-partial`,
`sinatra-jsonp`, `kaminari-sinatra`, `coffee-script`, `rdiscount`, the `scrapify`
gem, `bson_ext`) have been removed. The small slice of `scrapify` the app needs is
now vendored at `lib/scrapify.rb` (same `Scrapify::Scraper` / `Scrapify::Base` API,
rebuilt on modern Nokogiri). `partial`, `jsonp`, and `paginate` view helpers are
implemented locally in `helper.rb`.

## Cursor Cloud specific instructions

- **Install deps (local path avoids sudo):**
  `bundle config set --local path vendor/bundle` then `bundle install`.
  Not part of the startup update script, so run it manually on a fresh VM. SassC
  builds a native extension (needs `build-essential`, already present).
- **MongoDB must be running** for the app and any data flow. It is not auto-started:
  `mongod --dbpath /var/lib/mongodb --bind_ip 127.0.0.1 --port 27017`.
  Connection comes from `MONGODB_URI` / `MONGOLAB_URI`, defaulting to
  `mongodb://localhost:27017/apify`.
- **Run the app:** `bundle exec puma -p 9292 config.ru` (or `bundle exec rackup -p 9292`).
- **Stylesheets** are compiled from `public/stylesheets/sass/*.scss` to
  `public/stylesheets/*.css` once at boot (gitignored). Edit the `.scss` sources and
  restart to pick up changes.
- **Key routes:** `GET /resources` (UI), `GET /resources/new` (create form),
  `GET /api/:api_path.json` (scraped index), `GET /api/:api_path/:id.json` (one
  record by the resource's unique key), `GET /api_search.json?query=`.
- **Creating an API definition** posts `resource[name|description|html|api_path|key]`
  plus repeated `resource[dom_attributes][name|selector|selector_type][N]` triples;
  use `:placeholder:` tokens in the `html` URL for dynamic (query-param-driven) APIs,
  which are cached per-URL in the `data_caches` collection.
- New Relic (`newrelic_rpm`) only loads in `production` and is optional.
