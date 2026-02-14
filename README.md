# GitHub Sync Project

This repository provides a small helper script for committing and pushing changes to GitHub.

## Setup
1. Add a remote: `git remote add origin <GITHUB_URL>`
2. First push (if needed): `git push -u origin main`

## Usage
- Basic sync: `./sync.sh "commit message"`
- If message is omitted, a timestamp message is used.

## Staging behavior
- Default: stages tracked file changes only (`git add -u`)
- Include new/untracked files: `STAGE_ALL=1 ./sync.sh "commit message"`

This default is intentional to reduce accidental commits.
