# Instructions for agents

## Git workflow

- Work directly on `master`: commit there and push there. Don't create feature branches or pull requests unless asked to.
- Every push to `master` deploys to https://sudoku.sigurdt.no through GitHub Pages (`.github/workflows/pages.yml`),
  so build and check your changes before you push, and check afterwards that the deploy succeeded.
- Don't force-push `master` unless asked to.

## Building

- Use Node 6.17.1. The build tools (gulp 3, node-sass 3) don't work on modern Node versions.
- `npm install`, then `npm run build`. The result ends up in `dist`.
- The build exits successfully even when it fails, so look for `ERROR in` in the output.
- There are no automated tests. Check changes in a browser, in both light and dark mode and at desktop and phone sizes.
