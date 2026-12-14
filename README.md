# lu-workshop-site

Shared static site for the Laguna University AWS DevOps Workshop, Day 8-9.
Plain HTML, CSS and JS. No secrets. On Day 9 a GitHub Actions workflow zips the site and deploys it.

## Branch model

| Branch | Purpose |
|---|---|
| `main` | Production. Protected. Never push here. |
| `staging` | Integration. Open PRs into this branch. |
| `feature/<username>-<topic>` | Your own work. |

## How to contribute

1. Create `feature/<your-github-username>-<topic>` from `staging`.
2. Add your page at `participants/<your-github-username>/index.html`. Copy `participants/_template/` to make it. Do not edit the root `index.html`.
3. Open a pull request into `staging`. Never into `main`.
4. Another person reviews and approves (1 approval is required). Then merge.

Rules: `main` and `staging` are protected. Direct pushes are rejected. Changes under `.github/` need the trainer.

Step by step guides: `workshop-guide/`.

See `participants/README.md`.
