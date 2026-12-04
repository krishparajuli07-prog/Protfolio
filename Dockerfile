# syntax=docker/dockerfile:1.7
# Multi-stage: node build -> nginx-unprivileged runtime. No secrets in image.
# Vendor-neutral app: pure static dist/, no vendor SDK. Base images pinned by digest.
ARG NODE_TAG=24.23.0-alpine
ARG NGINX_TAG=stable-alpine
FROM node:${NODE_TAG}@sha256:da569d43a16b0fb87cfd57abdbf55e8bf7175a19683ebca4328bbddb68061a4c AS build
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm ci --no-audit --no-fund
COPY . .
ARG SITE_URL=https://krishparajuli.com.np
ARG BASE_PATH=
ENV SITE_URL=${SITE_URL} BASE_PATH=${BASE_PATH}
RUN npm run build

FROM nginxinc/nginx-unprivileged:${NGINX_TAG}@sha256:f5116ed4606f3eb015dd4a8e28cb9b351476dc0ad4bc6e9f93b19cec130cdf03 AS runtime
# Apply security updates for the pinned Alpine release.
USER root
# The upstream image pins Nginx and its loadable modules as a matching set.
RUN apk add --no-cache --upgrade \
      -X "https://nginx.org/packages/alpine/v$(cut -d. -f1,2 /etc/alpine-release)/main" \
      'nginx>=1.30.7-r0' nginx-module-xslt nginx-module-geoip \
      nginx-module-image-filter nginx-module-njs \
    && apk upgrade --no-cache \
    && nginx -t
ARG BASE_PATH=
COPY --from=build /app/dist /usr/share/nginx/html${BASE_PATH}/
COPY --from=build /app/deploy/generated/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/deploy/docker/headers.conf /etc/nginx/headers.conf
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1:8080/__health >/dev/null || exit 1
USER nginx
