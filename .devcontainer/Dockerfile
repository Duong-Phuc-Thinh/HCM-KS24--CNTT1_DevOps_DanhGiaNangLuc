FROM mcr.microsoft.com/devcontainers/java:1-17-bookworm
RUN rm -f /etc/apt/sources.list.d/yarn* && \
    if [ -f /etc/apt/sources.list ]; then sed -i '/yarnpkg/d' /etc/apt/sources.list; fi
