# github-runners

Custom GitHub Actions runner image for the wise-k8s homelab. Extends the stock
[`actions/actions-runner`](https://github.com/actions/runner) image with **AWS CLI v2**
and **Terraform**, so ARC jobs do not download those tools on every run.

Published as `sbwise/github-runners:<VERSION>`. Both `arc-tf` and `arc-dind` scale
sets use this image; Docker-in-Docker remains the ARC sidecar, not this image.

## Versioning

- **`VERSION`** — image semver (`X.Y.Z`); publish tag `sbwise/github-runners:<VERSION>`.
- **`Dockerfile` `FROM`** — pinned `ghcr.io/actions/actions-runner` digest.
- **`AWS_CLI_VERSION` / `TERRAFORM_VERSION`** — tool pins; bump in the Dockerfile
  (a `feat:` / `fix:` PR title drives the image semver).

Do not put JDK, Maven, or Go on this image — those run inside `docker build` on DinD jobs.

## CI/CD

This repo’s own workflows stay on GitHub-hosted `ubuntu-latest` (bootstrap: the
image cannot build itself until the first tag exists).

- **`pr.yml`** — Conventional Commit PR title drives a semver bump, then a Docker test build.
- **`release.yml`** — on merge to `main`, tags git + pushes `sbwise/github-runners:<VERSION>`.

OIDC → `dockerhub-role` → SSM; no Docker Hub secrets in GitHub.

## Cluster

After a release, pin the new digest in `wise-k8s` `gha-runner-scale-set` values
and re-vendor. Do not cut workflows over to a tag that is not on the scale set yet.
