#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

if [ "$#" -eq 0 ]; then
    set -- 8.4 8.5 8.6
fi

for php_version do
    echo "PHP $php_version"
    docker run --rm -v "$PWD:/src:ro" -w /app \
        "php:$php_version-cli-alpine" sh -eu -c '
            apk add --no-cache curl git unzip oniguruma-dev icu-dev nodejs npm >/dev/null
            if ! php -m | grep -qx mbstring; then
                docker-php-ext-install -j2 mbstring >/dev/null
            fi
            if ! php -m | grep -qx intl; then
                docker-php-ext-install -j2 intl >/dev/null
            fi

            cp -R /src/.env /src/.env.test /src/.yarnrc /src/bin /src/config \
                /src/public /src/resources /src/src /src/templates /src/tests \
                /src/translations /app/
            cp /src/composer.json /src/composer.lock /src/package.json \
                /src/yarn.lock /src/phpstan.dist.neon /src/phpunit.xml.dist \
                /src/symfony.lock /app/
            rm -rf public/assets/vendor
            rm -f config/reference.php config/schema.json

            curl --compressed -fsSL https://getcomposer.org/composer-stable.phar -o /tmp/composer.phar
            if ! php /tmp/composer.phar install --prefer-dist --no-interaction --no-progress >/tmp/composer.log 2>&1; then
                cat /tmp/composer.log
                exit 1
            fi
            npm install --global yarn@1 >/dev/null
            if ! yarn install --frozen-lockfile --non-interactive >/tmp/yarn.log 2>&1; then
                cat /tmp/yarn.log
                exit 1
            fi
            test -s public/assets/vendor/bootstrap/dist/css/bootstrap.min.css
            test -s public/assets/vendor/bootstrap/dist/js/bootstrap.min.js
            test -s public/assets/vendor/jquery/dist/jquery.min.js

            php vendor/bin/phpunit -c phpunit.xml.dist
            php vendor/bin/phpstan analyse --no-progress
            php bin/console lint:container --env=prod --no-debug
            php bin/console lint:twig templates --env=prod --no-debug
        '
done
