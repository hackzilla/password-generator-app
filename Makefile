test:
	php vendor/bin/phpunit -c phpunit.xml.dist

analyse:
	php vendor/bin/phpstan analyse --no-progress

test-matrix:
	sh scripts/test-php-matrix.sh
