FROM ubuntu:latest
USER root
RUN mkdir -p /workspace/discourse /shared/postgres_data /shared/redis \
 && chown -R discourse:discourse /workspace/discourse /shared/postgres_data /shared/redis

USER discourse
WORKDIR /workspace/discourse
ENV PGUSER=discourse \
    RAILS_DEVELOPMENT_HOSTS=.app.github.dev \
    SELENIUM_FORWARD_DEVTOOLS_TO_PORT=9229
