FROM golang:1.27-bookworm AS build
WORKDIR /src
RUN git clone --depth 1 https://github.com/jguernon/jasette.git .
ENV GOEXPERIMENT=jsonv2 CGO_ENABLED=1
RUN mkdir -p /out && \
  for pair in pont:jasette-pont pont-meta:jasette-meta pont-ig:jasette-ig pont-threads:jasette-threads pont-wa:jasette-wa pont-signal:jasette-signal pont-x:jasette-x pont-telegram:jasette-telegram pont-bluesky:jasette-bluesky pont-discord:jasette-discord pont-reddit:jasette-reddit pont-tiktok:jasette-tiktok pont-linkedin:jasette-linkedin pont-slack:jasette-slack pont-groupme:jasette-groupme pont-irc:jasette-irc pont-matrix:jasette-matrix pont-mastodon:jasette-mastodon pont-xmpp:jasette-xmpp pont-zulip:jasette-zulip serveur:jasette-serveur; do \
    dir=${pair%%:*}; bin=${pair##*:}; echo "== $bin"; (cd $dir && go build -o /out/$bin .) || echo "SKIP $bin"; \
  done; ls -la /out
FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates nodejs && rm -rf /var/lib/apt/lists/*
COPY --from=build /out /usr/lib/jasette
ENV JASETTE_DATA=/data
VOLUME ["/data"]
EXPOSE 47800
CMD ["/usr/lib/jasette/jasette-serveur", "--port", "47800", "--bin", "/usr/lib/jasette"]
