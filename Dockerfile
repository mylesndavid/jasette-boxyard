FROM debian:trixie-slim AS release
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl
WORKDIR /opt/jasette
# Upstream Linux build 10698 includes libsignal, Matrix with goolm and the Snapchat helper.
RUN set -eu; \
    test "$(dpkg --print-architecture)" = amd64; \
    curl -fsSL --retry 3 -o /tmp/jasette.tgz 'https://jonathanguernon.net/jasette/telecharger/jasette-1.0.20-linux-x86_64.tar.gz?v=10698'; \
    echo 'bf22ff0d4f3b49a8f71b0576e3c1c5b2402b756366a74cd2f53aa18c45dc2137  /tmp/jasette.tgz' | sha256sum -c -; \
    tar -xzf /tmp/jasette.tgz --strip-components=1; \
    rm -rf jasette icons *.py /tmp/jasette.tgz; \
    for name in serveur pont meta ig threads wa signal x telegram bluesky discord reddit tiktok linkedin slack groupme irc matrix mastodon xmpp zulip snapchat; do \
      test -x "jasette-$name"; \
    done

FROM node:24-trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/* \
    && install -d -o node -g node -m 700 /data
COPY --from=release /opt/jasette /usr/lib/jasette
COPY health.mjs /usr/lib/jasette/
ENV JASETTE_DATA=/data PATH="/usr/lib/jasette:${PATH}"
USER node
VOLUME ["/data"]
EXPOSE 47800
HEALTHCHECK --interval=30s --timeout=6s CMD ["node", "/usr/lib/jasette/health.mjs"]
ENTRYPOINT ["jasette-serveur", "--port", "47800", "--bin", "/usr/lib/jasette"]
CMD ["--services", "whatsapp,signal"]
