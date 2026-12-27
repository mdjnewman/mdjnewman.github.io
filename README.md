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

See the comments in `_includes/figure.html` and `_includes/video.html` for all the options.
Remove location data from photos before committing them.

## Deployment

GitHub Actions builds and deploys every push to `main`, using `.github/workflows/build.yml`.
