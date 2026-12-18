FROM ubuntu:26.04

# ttyd and tmux, plus a shell, git and the basics to fetch more tools.
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ttyd tmux bash git openssh-client ca-certificates curl tzdata less \
  && rm -rf /var/lib/apt/lists/*

# Common developer tools, space-separated; "none" installs nothing.
ARG DEV_PACKAGES="build-essential python3 unzip zip xz-utils wget jq openssh-client"
RUN if [ "$DEV_PACKAGES" != none ]; then \
      apt-get update \
      && apt-get install -y --no-install-recommends $DEV_PACKAGES \
      && rm -rf /var/lib/apt/lists/*; \
    fi

# The image's ubuntu user (uid 1000) owns the workspace volume.
RUN mkdir -p /workspace && chown ubuntu:ubuntu /workspace

ENV LANG=C.UTF-8 \
    TERM=xterm-256color \
    SHELL=/bin/bash \
    PATH=/home/ubuntu/.local/bin:$PATH

COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint
COPY --chmod=0755 tmux-session.sh /usr/local/bin/tmux-session

USER ubuntu
WORKDIR /workspace

EXPOSE 7681
ENTRYPOINT ["/usr/local/bin/entrypoint"]
