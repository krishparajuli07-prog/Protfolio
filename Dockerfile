# syntax=docker/dockerfile:1.7
# Multi-stage: node build -> nginx-unprivileged runtime. No secrets in image.
# Vendor-neutral app: pure static dist/, no vendor SDK. Base images pinned by digest.
ARG NODE_TAG=22.23.4-alpine
ARG NGINX_TAG=stable-alpine-slim
FROM node:${NODE_TAG}@sha256:0e1754758c2df4cfa3e68d59e2e1b7374bb7fd9ea6328eaaacf15cc934af8202 AS build
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm ci --no-audit --no-fund
COPY . .
ARG SITE_URL=https://krishparajuli.com.np
ARG BASE_PATH=
ENV SITE_URL=${SITE_URL} BASE_PATH=${BASE_PATH}
RUN npm run build

FROM nginx/nginx-unprivileged:${NGINX_TAG}@sha256:169b069632fc542f6cee7a4bc7df2c50c27364faa26df14a0fbff44ea2092607 AS runtime
# Apply the BusyBox fix released after the pinned image was built.
USER root
RUN apk add --no-cache --upgrade 'busybox>=1.37.0-r32' 'busybox-binsh>=1.37.0-r32' 'ssl_client>=1.37.0-r32'
ARG BASE_PATH=
COPY --from=build /app/dist /usr/share/nginx/html${BASE_PATH}/
COPY --from=build /app/deploy/generated/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/deploy/docker/headers.conf /etc/nginx/headers.conf
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1:8080/__health >/dev/null || exit 1
USER nginx
