# hypertele-server-docker

Docker image for the server of [hypertele](https://github.com/holepunchto/hypertele),
published to [`tetherto/hypertele-server`](https://hub.docker.com/r/tetherto/hypertele-server)
on Docker Hub. See the hypertele README for the available CLI arguments.

## Running

The image is intended to run with host networking (`--network host`), so HyperDHT
binds its port directly on the host instead of behind Docker's NAT, and `-l` can reach
services on the host's `127.0.0.1`:

```sh
docker run -d --name hypertele-server \
  --network host \
  -v "$PWD/config-server.json:/etc/hypertele/config.json:ro" \
  tetherto/hypertele-server:v1 \
  -l 22 -c /etc/hypertele/config.json
```

CLI arguments are passed after the image name. `-l` (or `-u`) and a seed are required.
The config file can set `seed`, `allow`, `keepAlive` and `compress`; other options, such as
`--address` and `--private`, must be passed as arguments.

The container runs as UID/GID `21656`, which must be able to read the config file. The
config file holds the seed, so do not make it world-readable.

The public key to connect to is printed in the logs. With `--private`, hypertele 1.2.0
prints the seed there too, so treat those logs as secret.

## Tags

The image is built for `linux/amd64` and `linux/arm64` and runs hypertele-server on
Node.js.

| Release tag | Promoted tags                    | Build            |
| ----------- | -------------------------------- | ---------------- |
| `v1.2.0-r1` | `v1`, `v1.2`, `v1.2.0`, `latest` | `docker build .` |
