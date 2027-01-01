# Jasette on Boxyard

This Linux amd64 image packages the [official Jasette release](https://jasette.net/) (1.0.20, build 10698, AGPL) and its Linux bridges. The Dockerfile pins the archive checksum. [Upstream source and build instructions](https://github.com/jguernon/jasette). iMessage requires macOS.

Use the tested image `ghcr.io/mylesndavid/jasette-boxyard:<commit SHA>` with one replica, a persistent volume at `/data` and **public HTTP disabled**. The server listens on TCP 47800 with its own TLS certificate. Use a private TCP connection that passes TLS through unchanged. An HTTPS proxy will break pairing.

The default command starts WhatsApp and Signal. To change this, override the command arguments, for example `["--services","whatsapp,signal,slack"]`. Use `node /usr/lib/jasette/health.mjs` as the Boxyard health command.

Run `jasette-serveur --jumeler` inside the running container to generate a ten-minute pairing code. Check the verification digits on the client. Use `jasette-serveur --appareils` to list paired devices. Keep codes private and back up the volume securely. It holds the server identity, sessions and media.

Pushes to main build the image, check the TLS greeting and both default bridge processes, then recreate the container on the same volume and check that its fingerprint survives. Only passing images are published to GHCR.
