# Dockerfile
FROM jenkins/jenkins:lts

# Become root to install packages
USER root

# Install build tools you need for the pipeline
# - python3, python3-venv, python3-pip: for virtualenv + pip
# - make, git: used by your Makefile and checkout
# - iverilog: simulator (Icarus Verilog)
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      python3 python3-venv python3-pip \
      make git iverilog ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# (Optional) speed up pip a bit and avoid cache in builds
ENV PIP_NO_CACHE_DIR=1

# Drop back to the jenkins user (very important)
USER jenkins
