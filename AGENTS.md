# apify

APIfy turns data on existing websites into JSON APIs by scraping them. Users
define a resource (a page URL and attributes by CSS or XPath) in the web UI,
preview it, and get a JSON/JSONP API, with cheat sheets and search. Sinatra 4
app on Ruby 4.0 with MongoDB (Mongoid 9). It used to run at apify.heroku.com;
Heroku's free tier is gone, so that site is offline. The APIfy apps in
github.com/apifyapps were built on its APIs.

## Commands

```sh
bundle install && npm install
npm run build          # TypeScript and styles -> public/build/
bundle exec puma       # http://localhost:9292, needs MongoDB
bundle exec rake test  # Ruby: routes, views, API and scraping (no MongoDB needed)
npm test               # TypeScript: selector finder, attribute rows, search
npm run typecheck
```

MongoDB comes from `MONGODB_URI` (or `MONGOLAB_URI`), else `mongodb://localhost:27017/apify`.

## Layout

- `app.rb`, `config.rb`, `config.ru`, `helper.rb`: the Sinatra app and settings
- `api.rb`, `api_search.rb`, `apps.rb`, `cheatsheet.rb`: route groups (APIs, search, apps, cheat sheets)
- `models/`: Mongoid models (`Resource`, counts, data cache)
- `views/`: server templates
- `src/javascripts/`: TypeScript, bundled by esbuild into `public/build/`
- `src/stylesheets/`: Sass plus vendored CSS (Bootstrap 5, Bootstrap Icons, spin.js, Code Prettify from npm)
- `examples/`: sample resource definitions
- `test/`: minitest tests and `test/javascripts/` node tests

## Conventions

- `public/build/` is build output; change `src/` instead.
- Ruby tests must run without MongoDB.

<!-- agentic-engineering:skills:start (managed by apify-commons/agentic-engineering-setup.sh) -->
## Agent skills

Skills live in `.agents/skills`, and `.claude/skills` is a symlink to it.
`.agents/skills.yaml` lists them: the pstack skills (start with `poteto-mode`,
which picks the right workflow for a task), the `pdlc-*` product development
skills, and `ponytail-review` for reviewing a change before a PR.

The skills come from git repos pinned as submodules in `.agents/skills-repos`,
which `git clone --recurse-submodules` leaves out. After cloning, and after editing `.agents/skills.yaml`, run
`.agents/install-skills.sh`. Don't edit files under `.agents/skills-repos`:
change a source's `ref` in `.agents/skills.yaml` instead. A skill made for this
repo alone goes in `.agents/skills/<name>/SKILL.md` as a normal folder.
Skills that need per-repo settings (the `pdlc-*` skills) keep them under
`config:` in `.agents/skills.yaml`, which is committed.
<!-- agentic-engineering:skills:end -->
