FROM ghcr.io/getpaseo/paseo:latest

# Stay root: the base entrypoint prepares the volumes, then drops to `paseo`.
USER root

# Time zone data for TZ.
RUN apt-get update \
  && apt-get install -y --no-install-recommends tzdata \
  && rm -rf /var/lib/apt/lists/*

# Agent CLIs as global npm packages, space-separated; empty installs none.
ARG PASEO_AGENT_PACKAGES="@anthropic-ai/claude-code @openai/codex opencode-ai"
RUN if [ -n "$PASEO_AGENT_PACKAGES" ]; then \
      npm install -g $PASEO_AGENT_PACKAGES && npm cache clean --force; \
    fi

# Terminals open bash, and tools installed into the home volume are on PATH.
ENV SHELL=/bin/bash \
    PATH=/home/paseo/.local/bin:$PATH
