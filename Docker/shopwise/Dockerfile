# syntax=docker/dockerfile:1

FROM amazonlinux:2023

ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8

ARG GITHUB_USERNAME
ARG REPOSITORY_NAME
ARG APPLICATION_CODE_FILE_NAME

RUN dnf update -y && \
    dnf install -y httpd php php-cli php-fpm php-mysqlnd php-bcmath php-ctype \
      php-fileinfo php-json php-mbstring php-openssl php-pdo php-gd \
      php-tokenizer php-xml php-curl git unzip curl glibc-langpack-en && \
    curl -fsSL https://packagecloud.io/install/repositories/github/git-lfs/script.rpm.sh | bash && \
    dnf install -y git-lfs && \
    git lfs install && \
    dnf clean all && rm -rf /var/cache/dnf

RUN sed -i '/^memory_limit =/ s/=.*$/= 256M/' /etc/php.ini && \
    sed -i '/^max_execution_time =/ s/=.*$/= 300/' /etc/php.ini && \
    sed -i '/<Directory "\/var\/www\/html">/,/<\/Directory>/ s/AllowOverride None/AllowOverride All/' /etc/httpd/conf/httpd.conf

WORKDIR /var/www/html

# The token is mounted only for this build step. It is not written to Git config.
# Clone, fetch LFS objects, unpack the application and remove Git metadata in one layer.
RUN --mount=type=secret,id=personal_access_token,required=true \
    set -eu; \
    token="$(cat /run/secrets/personal_access_token)"; \
    auth="$(printf 'x-access-token:%s' "$token" | base64 -w0)"; \
    git -c "http.extraheader=AUTHORIZATION: basic $auth" clone \
      "https://github.com/${GITHUB_USERNAME}/${REPOSITORY_NAME}.git" .; \
    git -c "http.extraheader=AUTHORIZATION: basic $auth" lfs pull; \
    unzip "${APPLICATION_CODE_FILE_NAME}.zip"; \
    cp -R "${APPLICATION_CODE_FILE_NAME}/." /var/www/html/; \
    rm -f .env bootstrap/cache/config.php; \
    rm -rf "${APPLICATION_CODE_FILE_NAME}" "${APPLICATION_CODE_FILE_NAME}.zip" .git .gitattributes

# Do not bake .env or database credentials into the image. Supply Laravel
# configuration as ECS task environment variables and Secrets Manager values.
RUN mkdir -p storage bootstrap/cache /run/php-fpm && \
    chown -R apache:apache storage bootstrap/cache && \
    chmod -R 775 storage bootstrap/cache

COPY AppServiceProvider.php app/Providers/AppServiceProvider.php
COPY start-services.sh /usr/local/bin/start-services.sh

RUN chmod 0755 /usr/local/bin/start-services.sh && \
    sed -i 's/\r$//' /usr/local/bin/start-services.sh

EXPOSE 80

CMD ["/usr/local/bin/start-services.sh"]
