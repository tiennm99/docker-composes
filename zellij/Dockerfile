FROM ubuntu:26.04

# A shell, git and the basics to fetch more tools; sqlite3 writes the login token.
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    bash git openssh-client ca-certificates curl tzdata less sqlite3 \
  && rm -rf /var/lib/apt/lists/*

# Common developer tools, space-separated; "none" installs nothing.
ARG DEV_PACKAGES="build-essential python3 unzip zip xz-utils wget jq openssh-client"
RUN if [ "$DEV_PACKAGES" != none ]; then \
      apt-get update \
      && apt-get install -y --no-install-recommends $DEV_PACKAGES \
      && rm -rf /var/lib/apt/lists/*; \
    fi

# Zellij's release binary for the build machine's architecture.
ARG ZELLIJ_VERSION=latest
RUN case "$ZELLIJ_VERSION" in \
      latest) url="https://github.com/zellij-org/zellij/releases/latest/download" ;; \
      *) url="https://github.com/zellij-org/zellij/releases/download/v${ZELLIJ_VERSION}" ;; \
    esac \
  && curl -fsSL "$url/zellij-$(uname -m)-unknown-linux-musl.tar.gz" \
    | tar -xzf - -C /usr/local/bin zellij \
  && zellij --version

# The image's ubuntu user (uid 1000) owns the workspace volume.
RUN mkdir -p /workspace && chown ubuntu:ubuntu /workspace

ENV LANG=C.UTF-8 \
    TERM=xterm-256color \
    SHELL=/bin/bash \
    PATH=/home/ubuntu/.local/bin:$PATH

COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint

USER ubuntu
WORKDIR /workspace

EXPOSE 8082
ENTRYPOINT ["/usr/local/bin/entrypoint"]
