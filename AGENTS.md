# Agent notes

The Jekyll source for <https://mdjnewman.me>. The [README](README.md) covers local
development, and the steps for adding photos and videos: follow them for any new media.

## Shipping a change

Push straight to `main`. That applies from a worktree or side branch too:

```sh
git fetch origin main && git rebase origin/main
git push origin HEAD:main
```

Pull requests are for Dependabot, whose updates merge themselves once the site builds.

Every push to `main` deploys to the live site if it builds and `check-404s.rb` passes.
Before pushing, run both, and look at the affected pages in `_site`:

```sh
docker run --rm --env JEKYLL_ENV=production \
  --volume "$PWD":/app --volume mdjnewman-site-gems:/usr/local/bundle --workdir /app \
  mdjnewman-site bash -c 'bundle install && bundle exec jekyll build &&
    bundle exec ruby check-404s.rb --update'
```

- `./dev.sh` creates the `mdjnewman-site` image. It then serves the site, which needs
  an interactive terminal.
- `--update` adds new pages and files to `_addresses.txt`. Commit that with your change.
- The first build in a checkout resizes every image. Later ones reuse `_site/generated`.
- On Windows, build in WSL from a clone on the Linux file system, as `/mnt/c` is slow.

After pushing, wait for the "Build and deploy" run to pass, then check the live page.

When a push changes nothing on the site, such as an edit to this file, put `[skip ci]` in
the last commit's message to skip the deploy.

## Hosting

Cloudflare proxies the site, which GitHub Pages hosts.

- **Analytics:** Cloudflare Web Analytics is the only analytics. Cloudflare adds the script
  to pages as it serves them, so it's absent from this repo and from `_site`. Its settings
  are in the Cloudflare dashboard. To see the script with `curl`, send a browser's
  `User-Agent`.
- **Caching:** Cloudflare and browsers cache CSS for hours. Link stylesheets with
  `?v={{ css_version }}`, as `_includes/head.html` does.

## Content

- A post's `category` is exactly `Software/Tech` or `Travel`. It decides which section
  page, feed and related posts the post appears in.
- A post's address comes from its date and file name. When changing either, add the old
  address to `redirect_from` in its front matter.
- `_addresses.txt` lists every address the site has published, and the build fails if one
  stops working. Only remove a line if Matt agrees to let that address 404.
- Jekyll publishes files in the root folder unless their names start with `_` or `.`. Add
  files that aren't part of the site to `exclude` in `_config.yml`.
