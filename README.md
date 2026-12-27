# mdjnewman.github.io
Jekyll project for my [personal website](https://mdjnewman.me).

Built using https://github.com/poole/lanyon

## Development

This needs Docker. It serves the site at http://localhost:4000:

```sh
./dev.sh
```

## Images and video

Add photos at full size, and Jekyll makes the smaller versions:

```liquid
{% include figure.html src="/public/images/2018/05/dc/capitol.jpg" alt="What the photo shows" %}
```

To open a photo from a link in a sentence, without showing it on the page:

```liquid
{% include photo-link.html src="/public/images/2016/07/sword-belt.jpg" text="a swordbelt" alt="What the photo shows" %}
```

Encode videos like this, which also removes the sound and metadata, and save a frame as the poster:

```sh
ffmpeg -i in.mp4 -map_metadata -1 -an -c:v libvpx-vp9 -crf 33 -b:v 2500k \
  -vf scale=1280:-2,format=yuv420p clip.webm
ffmpeg -i clip.webm -frames:v 1 -q:v 4 clip.jpg
```

See the comments in `_includes/figure.html` and `_includes/video.html` for all the options.
Remove location data from photos before committing them.

The first photo in a post is also its preview image when the post is shared. Set
`social_image` in the post's front matter to use a different one.

## Deployment

GitHub Actions builds and deploys every push to `main`, using `.github/workflows/build.yml`.

It doesn't deploy if `check-404s.rb` finds a broken link within the site, or an address in
`_addresses.txt` that no longer works. After adding a page, photo or other file, add its
address to that list:

```sh
docker run --rm --env JEKYLL_ENV=production \
  --volume "$PWD":/app --volume mdjnewman-site-gems:/usr/local/bundle --workdir /app \
  mdjnewman-site bash -c 'bundle install && bundle exec jekyll build &&
    bundle exec ruby check-404s.rb --update'
```
