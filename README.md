# ybhov.com

My personal website: a single Vue page, served from S3 through CloudFront.
The infrastructure is managed with [OpenTofu](https://opentofu.org) in [`infra/`](infra/README.md).

## Development

Requires [Bun](https://bun.sh).

```sh
bun install
bun dev            # local dev server
bun run lint
bun run build      # type-check and build to dist/
bun run test:e2e   # Playwright tests against the build
```

The first time you run the tests, install a browser with `bunx playwright install chromium`.

Work history lives in `src/employment.json`; everything else on the page is in `src/App.vue`.

## Deployment

Pushing to `main` builds, tests and deploys the site. The deploy step is skipped until the
infrastructure has been set up, as described in [`infra/README.md`](infra/README.md).
