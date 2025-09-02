# traefik.Dockerfile
FROM traefik:v2.3

# Копируем кастомные конфиги (если есть)
# COPY static/traefik/traefik.yml /etc/traefik/traefik.yml
# COPY static/traefik/dynamic.yml /etc/traefik/dynamic.yml

# Для локальной разработки пробрасываем Docker сокет
VOLUME [ "/var/run/docker.sock" ]

# Открываем порты
EXPOSE 80 443 8080

# Запуск Traefik с аргументами
ENTRYPOINT ["traefik"]
CMD ["traefik", "--api.insecure=true", "--providers.docker=true", "--providers.docker.exposedbydefault=false", "--entrypoints.web.address=:80", "--entrypoints.websecure.address=:443"]

