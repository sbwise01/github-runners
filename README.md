# github-runners

Custom GitHub Actions runner images for the wise-k8s homelab. One
[`images/Dockerfile`](images/Dockerfile) with a target per image, all based on
stock [`actions/actions-runner`](https://github.com/actions/runner).

| Target | Hub image | Tools |
|--------|-----------|--------|
| `aws-terraform` | `sbwise/github-runners-aws-terraform:<VERSION>` | AWS CLI v2, Terraform, GitHub CLI |

Both `arc-tf` and `arc-dind` scale sets use `aws-terraform`; Docker-in-Docker remains
the ARC sidecar, not a Dockerfile target.

Add a new image by adding a `FROM base AS <name>` target, a Docker Hub repo
`sbwise/github-runners-<name>`, and a matching `target` / `image` in the workflows.

## Versioning

- **`VERSION`** — repo semver (`X.Y.Z`); every target publishes that tag.
- **`images/Dockerfile` `base`** — pinned `ghcr.io/actions/actions-runner` digest.
- Tool pins (`AWS_CLI_VERSION`, `TERRAFORM_VERSION`, …) live as `ARG`s on the target.

Do not put JDK, Maven, or Go on these images — those run inside `docker build` on DinD jobs.

## CI/CD

This repo’s own workflows stay on GitHub-hosted `ubuntu-latest` until a cluster
scale set is pinned to a published tag.

- **`pr.yml`** — Conventional Commit PR title drives a semver bump, then a test build of each target.
- **`release.yml`** — on merge to `main`, tags git + pushes each `sbwise/github-runners-<target>:<VERSION>`.

OIDC → `dockerhub-role` → SSM; no Docker Hub secrets in GitHub.

## Cluster

After a release, pin the new digest in `wise-k8s` `gha-runner-scale-set` values
and re-vendor. Do not cut workflows over to a tag that is not on the scale set yet.
