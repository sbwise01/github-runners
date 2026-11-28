# syntax=docker/dockerfile:1

# Stock GitHub Actions runner plus tools every homelab workflow needs (AWS CLI,
# Terraform). Used by both arc-tf and arc-dind scale sets; DinD stays a sidecar.
# Do not change USER/CMD — ARC starts the runner with /home/runner/run.sh.
FROM ghcr.io/actions/actions-runner@sha256:6d0b2d80d80f143f77dcb676e50920100bbb547e39e883454d57f45ab8c31300

ARG AWS_CLI_VERSION=2.42.5
ARG TERRAFORM_VERSION=1.15.6

USER root

RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates curl unzip \
  && rm -rf /var/lib/apt/lists/*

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

USER runner
