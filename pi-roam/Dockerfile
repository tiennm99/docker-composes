FROM ubuntu:26.04

# A shell, git, and what the Pi Roam installer and the entrypoint need.
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates curl git less procps socat tzdata \
  && rm -rf /var/lib/apt/lists/*

# Common developer tools, space-separated; "none" installs nothing.
ARG DEV_PACKAGES="build-essential python3 unzip zip xz-utils wget jq openssh-client"
RUN if [ "$DEV_PACKAGES" != none ]; then \
      apt-get update \
      && apt-get install -y --no-install-recommends $DEV_PACKAGES \
      && rm -rf /var/lib/apt/lists/*; \
    fi

# /workspace owned by the image's ubuntu user (uid 1000), so a new named
# volume mounted there starts with that owner.
RUN install -d -o ubuntu -g ubuntu /workspace

ENV LANG=C.UTF-8 \
    SHELL=/bin/bash \
    PATH=/home/ubuntu/.local/bin:$PATH

COPY --chmod=u=rwX,go=rX public-host /usr/local/share/pi-roam/public-host
COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh
USER ubuntu
WORKDIR /workspace

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
