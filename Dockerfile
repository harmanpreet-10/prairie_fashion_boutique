# syntax=docker/dockerfile:1
# check=error=true

ARG RUBY_VERSION=3.4.10
FROM docker.io/library/ruby:$RUBY_VERSION-slim AS base

WORKDIR /rails

# Install runtime packages and image processing tools
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    curl \
    libjemalloc2 \
    libvips \
    sqlite3 \
    imagemagick && \
    ln -s /usr/lib/$(uname -m)-linux-gnu/libjemalloc.so.2 /usr/local/lib/libjemalloc.so && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Production environment configuration
ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development:test" \
    LD_PRELOAD="/usr/local/lib/libjemalloc.so"

# Build stage
FROM base AS build

# Install packages required to build Ruby gems
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    build-essential \
    git \
    libvips \
    libyaml-dev \
    pkg-config && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Copy application dependencies
COPY vendor/* ./vendor/
COPY Gemfile Gemfile.lock ./

# Install Bundler and application dependencies
RUN gem install bundler -v 4.0.23 --no-document && \
    BUNDLE_DEPLOYMENT=false BUNDLE_FROZEN=false bundle _4.0.23_ install && \
    rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git && \
    bundle _4.0.23_ exec bootsnap precompile -j 1 --gemfile

# Preserve the updated Linux lockfile
RUN cp Gemfile.lock /tmp/Gemfile.lock

# Copy application files
COPY . .

# Restore the updated lockfile
RUN cp /tmp/Gemfile.lock Gemfile.lock

# Precompile Bootsnap
RUN bundle exec bootsnap precompile -j 1 app/ lib/

# Prepare executable files for Linux
RUN chmod +x bin/* && \
    sed -i "s/\r$//g" bin/* && \
    sed -i 's/ruby\.exe$/ruby/' bin/*

# Compile production assets
RUN SECRET_KEY_BASE_DUMMY=1 ./bin/rails assets:precompile

# Final production image
FROM base

# Create a non-root user for security
RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash

USER 1000:1000

# Copy application and installed gems
COPY --chown=rails:rails --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"
COPY --chown=rails:rails --from=build /rails /rails

# Prepare the database at startup
ENTRYPOINT ["/rails/bin/docker-entrypoint"]

# Start the Rails application
EXPOSE 80

CMD ["./bin/thrust", "./bin/rails", "server"]