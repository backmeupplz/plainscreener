FROM rust:1.101-slim-bookworm@sha256:caa025454039d15b7ee1b7b546feda744fd691614fb9a9299c92b33459e0d7de AS build
RUN apt-get update && apt-get install -y --no-install-recommends make binaryen && rm -rf /var/lib/apt/lists/* \
    && rustup target add wasm32-unknown-unknown
WORKDIR /src
COPY . .
# CARGO_BUILD_JOBS keeps the build from starving a Base node on the same machine.
ARG CARGO_BUILD_JOBS=4
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/src/target \
    make wasm && cargo build --locked --release -p plainscreener && cp target/release/plainscreener /plainscreener

FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates fonts-inter fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /plainscreener /usr/local/bin/plainscreener
ENV DATA_DIR=/data LISTEN=0.0.0.0:8080
EXPOSE 8080
STOPSIGNAL SIGTERM
CMD ["plainscreener"]
