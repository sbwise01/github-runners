# syntax=docker/dockerfile:1

# One file, one target per runner image. Shared layers live in `base`.
# Do not change USER/CMD on leaf targets — ARC starts /home/runner/run.sh.
# DinD is an ARC sidecar, not a target in this file.

FROM ghcr.io/actions/actions-runner@sha256:6d0b2d80d80f143f77dcb676e50920100bbb547e39e883454d57f45ab8c31300 AS base

USER root
RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates curl unzip \
  && rm -rf /var/lib/apt/lists/*

# aws-terraform: tools every homelab workflow needs (OIDC/SSM + terraform + gh).
# Hub: sbwise/github-runners-aws-terraform:<VERSION>
FROM base AS aws-terraform

ARG AWS_CLI_VERSION=2.42.5
ARG TERRAFORM_VERSION=1.15.6
ARG GH_VERSION=2.106.0

RUN curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64-${AWS_CLI_VERSION}.zip" -o /tmp/awscliv2.zip \
  && unzip -q /tmp/awscliv2.zip -d /tmp \
  && /tmp/aws/install \
  && rm -rf /tmp/aws /tmp/awscliv2.zip \
  && aws --version

RUN curl -fsSL "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip" -o /tmp/terraform.zip \
  && unzip -q /tmp/terraform.zip -d /usr/local/bin \
  && chmod 755 /usr/local/bin/terraform \
  && rm /tmp/terraform.zip \
  && terraform version

RUN curl -fsSL "https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_amd64.tar.gz" -o /tmp/gh.tgz \
  && tar -xzf /tmp/gh.tgz -C /tmp \
  && install -m 755 "/tmp/gh_${GH_VERSION}_linux_amd64/bin/gh" /usr/local/bin/gh \
  && rm -rf /tmp/gh.tgz "/tmp/gh_${GH_VERSION}_linux_amd64" \
  && gh --version

USER runner
