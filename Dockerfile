# syntax=docker/dockerfile:1

# Node.js image for installing dependencies and as the base of the final image.
ARG NODE_IMAGE=node:24-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202
# Set automatically by buildx (amd64, arm64).
ARG TARGETARCH

# Installer: resolve dependencies from the lockfile for the target architecture.
FROM ${NODE_IMAGE} AS installer

# Inherits from top-level.
ARG TARGETARCH

ENV NODE_ENV=production

WORKDIR /home/hypertele-server/

COPY package.json package-lock.json ./

# Install inside the image to ensure bindings use the correct architecture.
# Native addons ship prebuilds for every platform, so drop all but the target.
RUN npm ci --omit=dev \
    && npm cache clean --force \
    && case "${TARGETARCH}" in \
        amd64) prebuild=linux-x64 ;; \
        arm64) prebuild=linux-arm64 ;; \
        *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
    && find node_modules -type d -path '*/prebuilds/*' -prune ! -name "${prebuild}" \
        -exec rm -rf {} +

# Final image: docker build .
FROM ${NODE_IMAGE}

ENV NODE_ENV=production

# Unprivileged runtime user with a fixed UID/GID for mounted file permissions.
RUN groupadd -g 21656 hypertele-server \
    && useradd \
        -u 21656 \
        -g 21656 \
        --no-log-init \
        --shell /usr/sbin/nologin \
        --create-home \
        hypertele-server

WORKDIR /home/hypertele-server/

# Keep application dependencies owned by root so the runtime user cannot modify them.
# Skip Bare-only prebuilds (*.bare), Node.js loads the *.node ones.
COPY --from=installer --exclude=**/prebuilds/**/*.bare /home/hypertele-server/node_modules ./node_modules

USER 21656:21656

ENTRYPOINT ["node", "/home/hypertele-server/node_modules/hypertele/server.js"]
