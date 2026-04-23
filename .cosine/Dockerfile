FROM ubuntu:latest
ENV DEBIAN_FRONTEND=noninteractive \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    TZ=UTC

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git build-essential pkg-config autoconf bison \
      libssl-dev libreadline-dev zlib1g-dev libyaml-dev libxml2-dev libxslt1-dev \
      libffi-dev libgmp-dev libncurses-dev libgdbm-dev uuid-dev \
      libpq-dev libjemalloc2 \
      imagemagick libvips-tools jhead jpegoptim optipng pngquant gifsicle advancecomp \
      sudo gosu tini netcat-openbsd locales gnupg lsb-release \
    && locale-gen en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

RUN install -d /usr/share/postgresql-common/pgdg \
    && curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc \
    && echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt noble-pgdg main" > /etc/apt/sources.list.d/pgdg.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends postgresql-16 postgresql-contrib-16 redis-server \
    && rm -rf /var/lib/apt/lists/*

RUN corepack enable \
    && corepack prepare pnpm@10.28.0 --activate

ENV MISE_DATA_DIR=/opt/mise \
    MISE_CONFIG_DIR=/opt/mise \
    MISE_CACHE_DIR=/opt/mise/cache \
    PATH=/opt/mise/shims:/usr/local/bin:/usr/bin:/bin
RUN curl -fsSL https://mise.run | sh \
    && install -m 0755 /root/.local/bin/mise /usr/local/bin/mise \
    && mise settings set ruby.compile false \
    && mise use -g ruby@3.4 \
    && ln -sf /opt/mise/shims/ruby /usr/local/bin/ruby \
    && ln -sf /opt/mise/shims/gem /usr/local/bin/gem \
    && ln -sf /opt/mise/shims/bundle /usr/local/bin/bundle \
    && ln -sf /opt/mise/shims/bundler /usr/local/bin/bundler \
    && ln -sf /opt/mise/shims/rake /usr/local/bin/rake

RUN gem install --no-document bundler

RUN set -e; \
    pg_ctlcluster 16 main start; \
    sudo -u postgres psql -c "CREATE ROLE discourse WITH LOGIN SUPERUSER CREATEDB CREATEROLE;"; \
    sudo -u postgres createdb -O discourse discourse_development; \
    sudo -u postgres createdb -O discourse discourse_test; \
    sudo -u postgres psql -d discourse_development -c "CREATE EXTENSION IF NOT EXISTS hstore; CREATE EXTENSION IF NOT EXISTS pg_trgm;"; \
    sudo -u postgres psql -d discourse_test        -c "CREATE EXTENSION IF NOT EXISTS hstore; CREATE EXTENSION IF NOT EXISTS pg_trgm;"; \
    pg_ctlcluster 16 main stop

RUN sed -ri "s/^#?listen_addresses.*/listen_addresses = '127.0.0.1'/" /etc/postgresql/16/main/postgresql.conf \
    && echo "local all all trust" > /tmp/hba_local \
    && grep -v '^local' /etc/postgresql/16/main/pg_hba.conf > /tmp/hba_rest \
    && cat /tmp/hba_local /tmp/hba_rest > /etc/postgresql/16/main/pg_hba.conf \
    && echo "host all all 127.0.0.1/32 trust" >> /etc/postgresql/16/main/pg_hba.conf \
    && rm /tmp/hba_local /tmp/hba_rest

ENV BUNDLE_PATH=/opt/bundle \
    BUNDLE_APP_CONFIG=/opt/bundle/config \
    GEM_HOME=/opt/bundle/ruby

RUN mkdir -p /opt/bundle \
    && bundle config set --global path /opt/bundle \
    && bundle config set --global jobs "$(nproc)" \
    && bundle config set --global without "" \
    && cd /workspace \
    && bundle install \
    && bundle exec ruby -e "require 'rails'; puts Rails::VERSION::STRING"
