FROM codercom/code-server:latest

# /workspace owned by coder, so a new named volume mounted there starts with
# that owner; the image's entrypoint opens its working directory.
USER root
RUN install -d -o coder -g coder /workspace
USER coder
WORKDIR /workspace

# Tools installed into home land on PATH.
ENV PATH=/home/coder/.local/bin:$PATH
