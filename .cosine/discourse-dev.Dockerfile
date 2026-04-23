FROM ubuntu:latest
# Discourse Development Environment
FROM discourse/discourse_dev:release

USER root

# Install minimal extras and ensure workspace exists
RUN apt-get update && apt-get install -y --no-install-recommends \
    vim nano htop curl \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /workspace/discourse \
    && chown -R discourse:discourse /workspace

# Set environment
ENV RAILS_ENV=development
ENV DISCOURSE_DEV_HOSTS=localhost,0.0.0.0,.app.github.dev
ENV UNICORN_BIND_ALL=true
ENV PGUSER=discourse
ENV PGPASSWORD=discourse
ENV PGHOST=localhost
ENV REDIS_URL=redis://localhost:6379
ENV PATH="/home/discourse/.rbenv/shims:/home/discourse/.rbenv/bin:$PATH"

# Symlink /src to workspace for convenience
RUN ln -sf /src /workspace/discourse

USER discourse
WORKDIR /workspace/discourse

# Keep container running
CMD ["tail", "-f", "/dev/null"]
