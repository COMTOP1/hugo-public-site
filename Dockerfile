FROM golang:1.27-trixie AS builder

ARG HUGO_VERSION=0.163.3

RUN apt-get update -q && apt-get install -qy --no-install-recommends git curl \
    && rm -rf /var/lib/apt/lists/* \
    && ARCH=$(dpkg --print-architecture) \
    && if [ "$ARCH" = "amd64" ]; then HUGO_ARCH="linux-amd64"; \
       elif [ "$ARCH" = "arm64" ]; then HUGO_ARCH="linux-arm64"; \
       else echo "Unsupported arch: $ARCH" && exit 1; fi \
    && curl -fsSL "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_extended_${HUGO_VERSION}_${HUGO_ARCH}.tar.gz" \
       -o /tmp/hugo.tar.gz \
    && tar -xzf /tmp/hugo.tar.gz -C /usr/local/bin hugo \
    && rm /tmp/hugo.tar.gz \
    && hugo version

WORKDIR /site

COPY . .
RUN hugo --minify --cleanDestinationDir

FROM nginx:alpine

COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /site/public /usr/share/nginx/html

EXPOSE 80
