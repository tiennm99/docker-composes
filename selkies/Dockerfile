FROM ghcr.io/selkies-project/selkies/desktop:latest-ubuntu26.04

USER root

# Common developer tools, space-separated; "none" installs nothing.
ARG DEV_PACKAGES="build-essential python3 unzip zip xz-utils wget jq openssh-client"
RUN if [ "$DEV_PACKAGES" != none ]; then \
      apt-get update \
      && apt-get install -y --no-install-recommends $DEV_PACKAGES \
      && rm -rf /var/lib/apt/lists/*; \
    fi

# Create /workspace owned by the desktop user, so a fresh volume there inherits it.
RUN install -d -o ubuntu -g ubuntu /workspace
USER ubuntu
