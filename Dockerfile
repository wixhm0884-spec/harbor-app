FROM golang:1.23-alpine AS build
WORKDIR /src
COPY refresh/ .
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o /refresh .
FROM alpine:3.20
RUN apk add --no-cache ca-certificates python3 curl gzip \
 && curl -sL https://github.com/MetaCubeX/mihomo/releases/download/v1.19.35/mihomo-linux-amd64-v1.19.35.gz | gzip -dc > /usr/local/bin/core \
 && curl -sL https://github.com/caddyserver/caddy/releases/download/v2.10.0/caddy_2.10.0_linux_amd64.tar.gz | tar -xz -C /tmp caddy \
 && mv /tmp/caddy /usr/local/bin/edge \
 && chmod +x /usr/local/bin/core /usr/local/bin/edge
COPY --from=build /refresh /usr/local/bin/refresh
COPY rootfs/ /
RUN chmod +x /usr/local/bin/start.sh /usr/local/bin/refresh
EXPOSE 8080
CMD ["/bin/sh", "/usr/local/bin/start.sh"]
