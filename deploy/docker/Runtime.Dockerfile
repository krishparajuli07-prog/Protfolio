FROM nginxinc/nginx-unprivileged:stable-alpine@sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03
# Apply security updates for the pinned Alpine release.
USER root
# The upstream image pins Nginx and its loadable modules as a matching set.
RUN apk add --no-cache --upgrade \
      -X "https://nginx.org/packages/alpine/v$(cut -d. -f1,2 /etc/alpine-release)/main" \
      'nginx>=1.30.7-r0' nginx-module-xslt nginx-module-geoip \
      nginx-module-image-filter nginx-module-njs \
    && apk upgrade --no-cache \
    && nginx -t
USER nginx
