FROM mariadb:11

# Установка переменных окружения через docker-compose (лучше не хардкодить)
ENV MYSQL_ROOT_PASSWORD=${MYSQL_PASSWORD}
ENV MYSQL_DATABASE=pathfinder

# Копируем init скрипты
COPY static/sql/init-db.sql /docker-entrypoint-initdb.d/
# Если есть zip, распаковать его заранее в SQL, MariaDB не умеет zip
# COPY pathfinder/export/sql/eve_universe.sql /docker-entrypoint-initdb.d/
# Не нужно ничего запускать вручную, entrypoint MariaDB сам всё поднимет
