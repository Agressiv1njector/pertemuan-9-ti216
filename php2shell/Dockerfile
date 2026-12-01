FROM php:8.4.26-apache

# PHP 8.4.26 = sebelum fix 8.4.27 (CVE-2026-109618 / CVE-2026-109619)
RUN mkdir -p /var/lib/php/sessions \
    && chown www-data:www-data /var/lib/php/sessions \
    && chmod 733 /var/lib/php/sessions

COPY lab.ini /usr/local/etc/php/conf.d/zz-lab.ini
COPY www/ /var/www/html/
RUN chown -R www-data:www-data /var/www/html

EXPOSE 80
