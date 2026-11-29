Password Generator App
======================

Demo
----

A setup version is available for use at [https://passwords.ofdan.com/](https://passwords.ofdan.com/)

Requirements
------------

* PHP 8.4 or newer
* Symfony 8.2 and Password Generator Bundle 7.x
* Composer 2 and Yarn 1 for installing dependencies

The human mode uses a bundled word list derived from the [EFF large word list](https://www.eff.org/files/2016/07/18/eff_large_wordlist.txt), with the dice numbers removed. EFF's material is available under [CC BY 4.0](https://www.eff.org/copyright). The default six-word passphrase follows [EFF's guidance](https://www.eff.org/dice).


Installation
---------------

You have three different ways to download the app.

a) Composer
-----------

```bash
composer create-project hackzilla/password-generator-app
```

b) Git
------

```bash
git clone git@github.com:hackzilla/password-generator-app.git
composer install
bin/console cache:clear --env=prod --no-debug
```

c) Download
-----------

https://github.com/hackzilla/password-generator-app/archive/master.zip


Once installed run:

```bash
composer install
yarn install --frozen-lockfile
bin/console cache:clear --env=prod --no-debug
```

Set a unique `APP_SECRET` in the production environment before serving traffic. The committed `.env` value is only a local default.

Testing
-------

Run `php vendor/bin/phpunit -c phpunit.xml.dist`, `php vendor/bin/phpstan analyse`, and `php bin/console lint:container --env=prod --no-debug`. GitHub Actions checks these commands on PHP 8.4–8.6 and installs the frontend assets used by the rendered pages.

With Docker running, `make test-matrix` runs the same checks locally on PHP 8.4, 8.5, and 8.6 in clean containers. To run one version, use `sh scripts/test-php-matrix.sh 8.6`.


Components
----------

* [Password Generator Library](https://github.com/hackzilla/password-generator)
* [Password Generator Bundle](https://github.com/hackzilla/password-generator-bundle)
