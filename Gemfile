# UNUSED. Kept only as a record of the github-pages pin. Neither the local
# preview nor CI uses this file any more: both use Gemfile.preview, because
# the site has its own _plugins and this bundle cannot run on a current Ruby.
source "https://rubygems.org"

gem "github-pages", group: :jekyll_plugins
gem "webrick"

# NOTE: this bundle does not run on Ruby 3.2+. github-pages pins Jekyll 3.9,
# whose Liquid 4.0.3 calls String#tainted?, removed in Ruby 3.2. For a local
# preview on a current Ruby use Gemfile.preview:
#   BUNDLE_GEMFILE=Gemfile.preview bundle install
#   BUNDLE_GEMFILE=Gemfile.preview bundle exec jekyll serve --drafts
