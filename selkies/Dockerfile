FROM ghcr.io/selkies-project/selkies/desktop:latest-ubuntu26.04

# Create /workspace owned by the desktop user, so a fresh volume there inherits it.
USER root
RUN install -d -o ubuntu -g ubuntu /workspace
USER ubuntu
