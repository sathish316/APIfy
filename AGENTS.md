# AGENTS

See `README.md` for the product overview (Scrapify-based "turn any website into a JSON API"
Sinatra app).

## Cursor Cloud specific instructions

APIfy is a legacy (~2012-era) Ruby/Sinatra app. It is **not currently buildable** on a modern
toolchain in this environment, and that is a known limitation rather than a setup defect.

- `Gemfile.lock` pins gems to versions that require a vintage Ruby 1.9.x / early-2.x runtime, e.g.
  `sinatra 1.2.7`, `activesupport 3.2.3`, `mongoid 2.4`, `bson_ext 1.6`, `nokogiri 1.5.5`, and
  `therubyracer 0.10.1` + `libv8 3.3.10.4`. These native extensions do not compile against modern
  GCC / OpenSSL 3 / libxml2.
- `bundle install` on the system Ruby (3.2) fails (e.g. installing `activesupport 3.2.3`).
- The app also requires **MongoDB** on `mongodb://localhost:27017` (db `apify`) at boot
  (see `config.rb`), or `MONGOLAB_URI`.

To run it you would need a vintage Ruby 1.9 environment (e.g. an old `ruby:1.9` Docker image) plus a
MongoDB instance; this has not been set up here.
