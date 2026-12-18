# The upstream image release to build on.
ARG OPENCODE_VERSION=2.6.3
FROM ghcr.io/anomalyco/opencode:${OPENCODE_VERSION}

# A shell, git and the basics the agent's commands need.
RUN apk add --no-cache \
      bash \
      ca-certificates \
      curl \
      git \
      openssh-client \
      tzdata

# Common developer tools, space-separated; "none" installs nothing.
ARG DEV_PACKAGES="build-base python3 unzip zip xz wget jq"
RUN if [ "$DEV_PACKAGES" != none ]; then \
      apk add --no-cache $DEV_PACKAGES; \
    fi

# The container user (root, as upstream) owns the workspace volume.
RUN mkdir -p /workspace

ENV SHELL=/bin/bash \
    PATH=/root/.local/bin:$PATH

WORKDIR /workspace
EXPOSE 4096
