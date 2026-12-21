## APIfy

APIfy converts data in any existing site to JSON API by scraping it.

Try http://apify.heroku.com

To get started:

* Try [this API](http://apify.heroku.com/resources/4fc2a166ae684d0001000004) and understand [how it's built](http://apify.heroku.com/resources/4fc2a166ae684d0001000004/edit)

* Read the [tutorial](http://apify.heroku.com/tutorial/create) to start creating your own APIs

## Development

You need Ruby 4.0 (see `.ruby-version`), Node.js 22.18 or newer, and MongoDB.

```sh
bundle install
npm install
npm run build          # TypeScript and styles -> public/build/
bundle exec puma       # http://localhost:9292
```

The app connects to `MONGODB_URI` (or `MONGOLAB_URI`), and to
`mongodb://localhost:27017/apify` when neither is set.

Front-end code is TypeScript in `src/javascripts/`, bundled with esbuild.
Styles are in `src/stylesheets/` (Sass for the app, plus Bootstrap 5,
Bootstrap Icons, spin.js and Code Prettify from npm).

### Tests

```sh
bundle exec rake test  # Ruby: routes, views, API and scraping (no MongoDB needed)
npm test               # TypeScript: selector finder, attribute rows, search
npm run typecheck
```

### Deploying to Heroku

Add the Node.js buildpack before the Ruby one, so `npm run build`
(`heroku-postbuild`) runs before the app starts:

```sh
heroku buildpacks:add --index 1 heroku/nodejs
```
