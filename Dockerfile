FROM ruby:3.3.3
# RUN apk update && apk add nodejs npm
ENV DATABASE_HOST=db
WORKDIR /app
COPY Gemfile /app/Gemfile
COPY Gemfile.lock /app/Gemfile.lock
RUN bundle install
COPY . /app

# Start the server by default, this can be overwritten at runtime
EXPOSE 3000
CMD ["./bin/rails", "server", "-b", "0.0.0.0"]

# # Используем официальный образ Ruby как базовый
# FROM ruby:3.3.3-alpine

# # Устанавливаем рабочую директорию в контейнере
# WORKDIR /app

# # Копируем Gemfile и файлы конфигурации
# COPY Gemfile* ./

# # Устанавливаем необходимые зависимости системы
# RUN apk add --no-cache postgresql-client build-base

# # Устанавливаем gem 'pg' до bundle install
# RUN apk add postgresql-dev && gem install pg


# # Устанавливаем gems
# # RUN bundle install --jobs 20 --retry 5

# RUN set -ex && \
#        apk update && \
#        apk add --no-cache build-base ruby-dev && \
#        gem install bundler && \
#        bundle config jobs 20 retry 5 && \
#        timeout 3600 bundle install

# # Копируем все файлы проекта в рабочую директорию
# COPY . .

# # Устанавливаем PostgreSQL как зависимость (если необходимо)
# RUN apk add postgresql-dev && gem install pg

# # Запускаем команду для выполнения миграций базы данных, если они есть
# RUN bundle exec rake db:migrate

# # Обеспечиваем доступ к порту 3000
# EXPOSE 3000

# # Команда по умолчанию для запуска приложения
# CMD ["rails", "server", "-b", "0.0.0.0"]

#   FROM ruby:3.3.3-alpine

#    # Устанавливаем рабочую директорию в контейнере
#    WORKDIR /app

#    # Копируем Gemfile и файлы конфигурации
#    COPY Gemfile* ./

#    # Устанавливаем необходимые зависимости системы
#    RUN apk add --no-cache postgresql-client build-base tzdata

#    # Устанавливаем gems
#    RUN bundle install --jobs 20 --retry 5

#    # Копируем все файлы проекта в рабочую директорию
#    COPY . .

#    # Запускаем команду для выполнения миграций базы данных, если они есть
#    RUN bundle exec rake db:migrate

#    # Обеспечиваем доступ к порту 3000
#    EXPOSE 3000

#    # Команда по умолчанию для запуска приложения
#    CMD ["rails", "server", "-b", "0.0.0.0"]
#    ```

# 4. **Соберите и запустите контейнер Docker:**

#    После обновления Dockerfile, соберите ваш образ и запустите контейнер:

#    ```bash
#    docker build -t your-app-name .
#    docker run -p 3000:3000 --name your-app-container -d your-app-name


# # syntax = docker/dockerfile:1

# # Make sure RUBY_VERSION matches the Ruby version in .ruby-version and Gemfile
# ARG RUBY_VERSION=3.3.3
# FROM registry.docker.com/library/ruby:$RUBY_VERSION-slim as base

# # Rails app lives here
# WORKDIR /rails

# # Set production environment
# ENV RAILS_ENV="production" \
#     BUNDLE_DEPLOYMENT="1" \
#     BUNDLE_PATH="/usr/local/bundle" \
#     BUNDLE_WITHOUT="development"


# # Throw-away build stage to reduce size of final image
# FROM base as build

# # Install packages needed to build gems
# RUN apt-get update -qq && \
#     apt-get install --no-install-recommends -y build-essential git libpq-dev libvips pkg-config

# # Install application gems
# COPY Gemfile Gemfile.lock ./
# RUN bundle install && \
#     rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git && \
#     bundle exec bootsnap precompile --gemfile

# # Copy application code
# COPY . .

# # Precompile bootsnap code for faster boot times
# RUN bundle exec bootsnap precompile app/ lib/


# # Final stage for app image
# FROM base

# # Install packages needed for deployment
# RUN apt-get update -qq && \
#     apt-get install --no-install-recommends -y curl libvips postgresql-client && \
#     rm -rf /var/lib/apt/lists /var/cache/apt/archives

# # Copy built artifacts: gems, application
# COPY --from=build /usr/local/bundle /usr/local/bundle
# COPY --from=build /rails /rails

# # Run and own only the runtime files as a non-root user for security
# RUN useradd rails --create-home --shell /bin/bash && \
#     chown -R rails:rails db log storage tmp
# USER rails:rails

# # Entrypoint prepares the database.
# ENTRYPOINT ["/rails/bin/docker-entrypoint"]

# # Start the server by default, this can be overwritten at runtime
# EXPOSE 3000
# CMD ["./bin/rails", "server"]
