# Jasette on Boxyard

This Linux amd64 image packages the [official Jasette release](https://jasette.net/) (1.0.20, build 10698, AGPL) and its Linux bridges. The Dockerfile pins the archive checksum. [Upstream source and build instructions](https://github.com/jguernon/jasette). iMessage requires macOS.

Use the tested image `ghcr.io/mylesndavid/jasette-boxyard:<commit SHA>` with one replica, a persistent volume at `/data` and **public HTTP disabled**. The server listens on TCP 47800 with its own TLS certificate. Use a private TCP connection that passes TLS through unchanged. An HTTPS proxy will break pairing.

The default command starts WhatsApp and Signal. To change this, override the command arguments, for example `["--services","whatsapp,signal,slack"]`. Use `node /usr/lib/jasette/health.mjs` as the Boxyard health command.

Run `jasette-serveur --jumeler` inside the running container to generate a ten-minute pairing code. Check the verification digits on the client. Use `jasette-serveur --appareils` to list paired devices. Keep codes private and back up the volume securely. It holds the server identity, sessions and media.

Pushes to main build the image, check the TLS greeting and both default bridge processes, then recreate the container on the same volume and check that its fingerprint survives. Only passing images are published to GHCR.

## Private access from a phone or laptop

Deploy [tailscale.boxyard.json](tailscale.boxyard.json) as a second service in the same Boxyard project and on the same server. It is a request body for `POST /api/projects/{project}/resources`. It assumes the Jasette service slug is `jasette`. Adjust the TCP destination in the file if the slug differs.

1. Open the connector's private logs and follow the Tailscale device login link. Confirm the device name and tailnet. If it expires, restart the connector and use the newest link. Keep the login URL private.
2. Limit access to the connector's TCP port 47800 to your devices in the tailnet policy. Keep the connector's state volume so it retains its identity across restarts.
3. Connect your phone to the same tailnet. Enter `jasette:47800` in the Jasette client with MagicDNS enabled, or use the connector's Tailscale IP and port. Pair each device separately.

The connector uses userspace networking and Tailscale Serve in TCP forwarding mode. Jasette handles TLS and client pairing. Both services stay private. No host port, public Funnel, privileged container or Docker socket is needed.
