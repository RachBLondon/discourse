# Discourse Development Environment for Cosine
# This uses the official Discourse development image with adaptations for CX

FROM discourse/discourse_dev:release

USER root

# Install extra tools and prepare workspace
RUN apt-get update && apt-get install -y --no-install-recommends \
    vim nano htop curl \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /workspace/discourse \
    && chown -R discourse:discourse /workspace

# Environment variables for development
ENV RAILS_ENV=development
ENV DISCOURSE_DEV_HOSTS=localhost,0.0.0.0,.app.github.dev
ENV UNICORN_BIND_ALL=true
ENV PGUSER=discourse
ENV PGPASSWORD=discourse
ENV PGHOST=localhost
ENV REDIS_URL=redis://localhost:6379
ENV PATH="/home/discourse/.rbenv/shims:/home/discourse/.rbenv/bin:$PATH"

# The official image mounts source at /src - symlink to workspace
RUN ln -sf /src /workspace/discourse

USER discourse
WORKDIR /workspace/discourse

# Keep container running without starting full boot (we'll do that interactively)
CMD ["tail", "-f", "/dev/null"]
