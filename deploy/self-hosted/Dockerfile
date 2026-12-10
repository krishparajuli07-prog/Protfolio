FROM nginx/nginx-unprivileged:stable-alpine-slim@sha256:169b069632fc542f6cee7a4bc7df2c50c27364faa26df14a0fbff44ea2092607
# Apply the BusyBox fix released after the pinned image was built.
USER root
RUN apk add --no-cache --upgrade 'busybox>=1.37.0-r32' 'busybox-binsh>=1.37.0-r32' 'ssl_client>=1.37.0-r32'
ARG BASE_PATH=
COPY dist/ /usr/share/nginx/html${BASE_PATH}/
COPY deploy/generated/nginx.conf /etc/nginx/conf.d/default.conf
COPY deploy/docker/headers.conf /etc/nginx/headers.conf
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --retries=3 CMD wget -qO- http://127.0.0.1:8080/__health >/dev/null || exit 1
USER nginx
