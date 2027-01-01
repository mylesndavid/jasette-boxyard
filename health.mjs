import { connect } from "node:tls";
import { execFileSync } from "node:child_process";
import { createInterface } from "node:readline";

// Jasette uses a self-signed certificate. Pin the one stored on the local volume.
const expected = execFileSync("jasette-serveur", ["--empreinte"], { encoding: "utf8" }).trim();
const socket = connect({
  host: "127.0.0.1", port: 47800, minVersion: "TLSv1.3", rejectUnauthorized: false,
});
process.exitCode = 1;
socket.setTimeout(4000, () => socket.destroy());
createInterface({ input: socket }).once("line", line => {
  const fingerprint = socket.getPeerCertificate().fingerprint256.replaceAll(":", "").toLowerCase();
  const greeting = JSON.parse(line);
  if (fingerprint === expected && greeting.jasette === "serveur" && greeting.version === 1) {
    process.exitCode = 0;
  }
  socket.destroy();
});
