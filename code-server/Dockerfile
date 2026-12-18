FROM codercom/code-server:latest

USER root

# Common developer tools, space-separated; "none" installs nothing.
ARG DEV_PACKAGES="build-essential python3 unzip zip xz-utils wget jq openssh-client"
RUN if [ "$DEV_PACKAGES" != none ]; then \
      apt-get update \
      && apt-get install -y --no-install-recommends $DEV_PACKAGES \
      && rm -rf /var/lib/apt/lists/*; \
    fi

# /workspace owned by coder, so a new named volume mounted there starts with
# that owner; the image's entrypoint opens its working directory.
RUN install -d -o coder -g coder /workspace
USER coder
WORKDIR /workspace

# Tools installed into home land on PATH.
ENV PATH=/home/coder/.local/bin:$PATH
