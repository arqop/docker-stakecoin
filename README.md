# ARQOP Stakecoin image

Packages the upstream Stakecoin v1.1.0.1 Linux amd64 daemon binary. It verifies the official archive SHA-256 and supplies the old shared-library ABIs the binary needs; it does not compile Stakecoin source.

- Upstream: <https://github.com/astera33/stakecoin>
- ARQOP source fork: <https://github.com/arqop/stakecoin>
- Image: `ghcr.io/arqop/stakecoin:v1.1.0.1`
- Mainnet P2P: TCP 16814; RPC TCP 16815 is not published
- Data and home: `/home/stakecoin/.stakecoin`, UID/GID 10001

Build and smoke-check on Elias from this directory:

```sh
docker build --platform linux/amd64 -t ghcr.io/arqop/stakecoin:v1.1.0.1 .
docker run --rm ghcr.io/arqop/stakecoin:v1.1.0.1 -version
```

Pushing tag `v1.1.0.1` runs the GitHub Actions smoke check and publishes the versioned image and `latest` to GHCR. To run Compose, copy `stakecoin.conf.example` to `stakecoin.conf`, set unique RPC credentials, then create `stakecoin-data` with ownership `10001:10001`. Do not commit the config or data. The image runs `stakecoind` directly as the unprivileged daemon user.

The Docker files use the MIT license in `LICENSE`; the upstream Stakecoin license is included at `licenses/upstream-COPYING`.
