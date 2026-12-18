FROM ubuntu:26.04

# A shell and git, the tools the entrypoint uses, and the libraries, virtual
# display and fonts the Orca app needs to run headless.
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates curl git jq less procps \
    libatk-bridge2.0-0 libatspi2.0-0 libasound2t64 libdrm2 libgbm1 \
    libgtk-3-0 libnss3 libxcomposite1 libxdamage1 libxfixes3 \
    libxkbcommon0 libxrandr2 libxss1 \
    xvfb xauth dbus-x11 \
    fonts-liberation fonts-noto-color-emoji \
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

# APPIMAGE_EXTRACT_AND_RUN runs the AppImage without FUSE.
ENV LANG=C.UTF-8 \
    APPIMAGE_EXTRACT_AND_RUN=1 \
    PATH=/home/ubuntu/.local/bin:$PATH

COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh
USER ubuntu
WORKDIR /workspace

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
