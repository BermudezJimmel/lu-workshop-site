# lu-workshop-site

Shared static site for the Laguna University AWS DevOps Workshop, Day 8-9.
Plain HTML, CSS and JS. No build step. No secrets.

## Branch model

| Branch | Purpose |
|---|---|
| `main` | Production. Protected. Never push here. |
| `staging` | Integration. Open PRs into this branch. |
| `feature/<username>-<topic>` | Your own work. |

## How to contribute

1. Create `feature/<your-github-username>-<topic>` from `staging`.
2. Add your page at `participants/<your-github-username>/index.html`.
3. Open a pull request into `staging`. Never into `main`.
4. Wait for review, then merge.

See `participants/README.md`.
