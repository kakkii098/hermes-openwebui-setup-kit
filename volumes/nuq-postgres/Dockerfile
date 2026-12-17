ARG PG_MAJOR=16
FROM postgres:${PG_MAJOR}

RUN apt-get update \
    && apt-get install -y --no-install-recommends "postgresql-${PG_MAJOR}-cron" \
    && rm -rf /var/lib/apt/lists/*

RUN { \
      echo "shared_preload_libraries = 'pg_cron'"; \
      echo "cron.database_name = 'postgres'"; \
    } >> /usr/share/postgresql/postgresql.conf.sample