# muzso

FROM php:8.3.37-fpm-trixie

RUN set -eux; \
	\
	# update APT package cache
	apt-get update \
	# update pecl channel definitions
	# https://github.com/docker-library/php/issues/443
	&& pecl update-channels \
	# GD with freetype
        && apt-get install -y --no-install-recommends \
		# Runtime libraries
		libfreetype6 \
		libjpeg62-turbo \
		libpng16-16 \
		# Build dependencies
		libfreetype-dev \
		libjpeg62-turbo-dev \
		libpng-dev \
	&& docker-php-ext-configure gd --with-freetype --with-jpeg \
	&& docker-php-ext-install -j$(nproc) \
		gd \
	&& apt-get purge --auto-remove -y \
		libfreetype-dev \
		libjpeg62-turbo-dev \
		libpng-dev \
	# Uploadprogress
	&& pecl install uploadprogress \
	&& docker-php-ext-enable uploadprogress \
	# MySQL
	&& docker-php-ext-install -j$(nproc) \
		mysqli \
		pdo_mysql \
	# ImageMagick
	&& apt-get install -y --no-install-recommends \
		# Runtime libraries
		libmagickwand-7.q16-10 \
		# Build dependencies
		libmagickwand-dev \
	&& yes "" | pecl install imagick \
	&& docker-php-ext-enable imagick \
	&& apt-get purge --auto-remove -y \
		libmagickwand-dev \
	# clean up
	&& apt-get clean \
	&& rm -rf /var/lib/apt/lists/* \
	&& (sh -c "rm -rf /tmp/*" 2> /dev/null || true) \
	&& (sh -c "rm -rf /var/tmp/*" 2> /dev/null || true) \
	\
	# create a link to the production "php.ini"
	&& cd "$PHP_INI_DIR" \
	&& ln -s php.ini-production php.ini \
	\
	# smoke test
	&& php --version

