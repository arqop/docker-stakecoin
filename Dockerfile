FROM debian:bookworm-slim AS release
ARG TARGETARCH
RUN case "$TARGETARCH" in amd64) ;; *) echo "Stakecoin v1.1.0.1 provides only an amd64 Linux daemon" >&2; exit 1 ;; esac
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp/release
RUN curl --fail --silent --show-error --location --retry 3 \
      https://github.com/astera33/stakecoin/releases/download/v1.1.0.1/stakecoin-daemon-linux.zip \
      --output stakecoin-daemon-linux.zip \
    && echo '06b1f75ec2a1267d358d60b20f492ba0987b3491d43d57b94925dbd9d4a80786  stakecoin-daemon-linux.zip' \
      | sha256sum --check --strict \
    && unzip stakecoin-daemon-linux.zip stakecoind \
    && install -D -m 0755 stakecoind /out/stakecoind

# Upstream binary needs Xenial-era Boost, Berkeley DB, OpenSSL and miniupnpc ABIs.
FROM ubuntu:16.04 AS compatibility
RUN apt-get update && apt-get install -y --no-install-recommends \
      libboost-system1.58.0 libboost-filesystem1.58.0 \
      libboost-program-options1.58.0 libboost-thread1.58.0 \
      libdb5.3++ libssl1.0.0 libminiupnpc10 \
    && mkdir -p /out \
    && cd /usr/lib/x86_64-linux-gnu \
    && cp -L libboost*.so.1.58.0 libdb_cxx-5.3.so libminiupnpc.so.10 \
      /lib/x86_64-linux-gnu/libssl.so.1.0.0 /lib/x86_64-linux-gnu/libcrypto.so.1.0.0 /out/

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends libstdc++6 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 stakecoin \
    && useradd --uid 10001 --gid 10001 --create-home --home-dir /home/stakecoin --shell /usr/sbin/nologin stakecoin \
    && mkdir -p /home/stakecoin/.stakecoin \
    && chown -R 10001:10001 /home/stakecoin
COPY --from=compatibility /out/ /usr/local/lib/stakecoin/
COPY --from=release /out/stakecoind /usr/local/bin/stakecoind
COPY licenses/upstream-COPYING /usr/share/doc/stakecoin/upstream-COPYING
RUN echo /usr/local/lib/stakecoin > /etc/ld.so.conf.d/stakecoin.conf \
    && ldconfig \
    && ldd /usr/local/bin/stakecoind > /tmp/stakecoin-libraries \
    && ! grep -F 'not found' /tmp/stakecoin-libraries \
    && rm /tmp/stakecoin-libraries
ENV HOME=/home/stakecoin
WORKDIR /home/stakecoin
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
USER 10001:10001
VOLUME ["/home/stakecoin/.stakecoin"]
EXPOSE 16814
HEALTHCHECK --interval=30s --timeout=10s --start-period=2m --retries=3 CMD stakecoind -datadir=/home/stakecoin/.stakecoin -conf=/home/stakecoin/.stakecoin/stakecoin.conf getblockcount >/dev/null || exit 1
ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["-datadir=/home/stakecoin/.stakecoin", "-conf=/home/stakecoin/.stakecoin/stakecoin.conf", "-daemon=0", "-printtoconsole"]
