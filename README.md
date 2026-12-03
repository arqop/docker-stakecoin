# ARQOP Stakecoin image

[![Image build](https://github.com/arqop/docker-stakecoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-stakecoin/actions/workflows/publish.yml)

Packages the upstream Stakecoin v1.1.0.1 Linux amd64 daemon binary. It verifies the official archive SHA-256 and supplies the old shared-library ABIs the binary needs; it does not compile Stakecoin source.

- Upstream: <https://github.com/astera33/stakecoin>
- ARQOP source fork: <https://github.com/arqop/stakecoin>
- Image: `ghcr.io/arqop/stakecoin:v1.1.0.1-arqop1`
- Mainnet P2P: TCP 16814; RPC TCP 16815 is not published
- Data and home: `/home/stakecoin/.stakecoin`, UID/GID 10001

Build and smoke-check on Elias from this directory:

```sh
docker build --platform linux/amd64 -t ghcr.io/arqop/stakecoin:v1.1.0.1-arqop1 .
docker run --rm ghcr.io/arqop/stakecoin:v1.1.0.1-arqop1 -version
```

Pushing tag `v1.1.0.1` runs the GitHub Actions smoke check and publishes the versioned image and `latest` to GHCR. To run Compose, copy `stakecoin.conf.example` to `stakecoin.conf`, set unique RPC credentials, then create `stakecoin-data` with ownership `10001:10001`. Do not commit the config or data. The image runs `stakecoind` directly as the unprivileged daemon user.

The Docker files use the MIT license in `LICENSE`; the upstream Stakecoin license is included at `licenses/upstream-COPYING`.

## RPC credentials and access

The daemon reads unique `STAKECOIN_RPC_USER` and `STAKECOIN_RPC_PASSWORD` values from the parent `/mnt/disk6/arqop/.env` through read-only Compose secrets. Its entrypoint applies them to `/home/stakecoin/.stakecoin/stakecoin.conf` at startup and keeps that file at mode 0600. RPC is restricted to loopback and the dedicated `10.240.22.0/24` backend network; RPC is not published on the host. P2P remains published on the coin's existing port. To rotate credentials, update those two values in the root `.env` and recreate `stakecoin` with `docker compose up -d stakecoin` from `/mnt/disk6/arqop`; a plain container restart does not refresh Compose secrets.
