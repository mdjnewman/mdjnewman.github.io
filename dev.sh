#!/usr/bin/env bash
#
# Serves the site at http://localhost:4000, with drafts, using Docker. The first
# run is slow, as it installs the gems and resizes every image.

set -o errexit

cd "$(dirname "$0")"

docker build --tag mdjnewman-site - <<'DOCKERFILE'
FROM ruby:3.3
RUN apt-get update && apt-get install --yes --no-install-recommends libvips-tools
DOCKERFILE

docker run --rm --interactive --tty \
  --publish 4000:4000 \
  --volume "$PWD":/app \
  --volume mdjnewman-site-gems:/usr/local/bundle \
  --workdir /app \
  mdjnewman-site \
  bash -c 'bundle install && bundle exec jekyll serve --host 0.0.0.0 --drafts'
