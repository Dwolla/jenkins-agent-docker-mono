ARG CORE_TAG

FROM dwolla/jenkins-agent-core:$CORE_TAG

LABEL maintainer="Dwolla Dev <dev+jenkins-mono@dwolla.com>"
LABEL org.label-schema.vcs-url="https://github.com/Dwolla/jenkins-agent-docker-mono"

USER root

# Mono 6.12 from Debian (the core image is trixie). mono-project.com's own repo stops at buster.
# xbuild compiles with mcs; Debian's Mono has no Roslyn csc.
RUN apt-get update \
 && apt-get install -y --no-install-recommends mono-devel mono-xbuild ca-certificates-mono \
 && rm -rf /var/lib/apt/lists/*

# `nuget` for builds that call it: 6.6.1, the version the old image got from mono-project.com's
# repo. Debian trixie doesn't package it. Pinned by checksum.
ADD --checksum=sha256:d9e2d4db12ff444b684a40cbeb2775a2adf3f65980e8a55f3c006faec2b89b7c \
    https://dist.nuget.org/win-x86-commandline/v6.6.1/nuget.exe /usr/local/lib/nuget/nuget.exe
RUN chmod 644 /usr/local/lib/nuget/nuget.exe \
 && printf '#!/bin/sh\nexec mono /usr/local/lib/nuget/nuget.exe "$@"\n' > /usr/local/bin/nuget \
 && chmod 755 /usr/local/bin/nuget

USER jenkins
