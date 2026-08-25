ARG DEBIAN_VERSION=13.6
FROM docker.io/gautada/debian:$DEBIAN_VERSION as CONTAINER

ARG IMAGE_NAME=n8n
ARG IMAGE_VERSION=2.1.5

# ╭――――――――――――――――――――╮
# │ METADATA           │
# ╰――――――――――――――――――――╯
LABEL org.opencontainers.image.title="${IMAGE_NAME}"
LABEL org.opencontainers.image.description="An n8n self-hosted server."
LABEL org.opencontainers.image.url="https://hub.docker.com/r/gautada/n8n"
LABEL org.opencontainers.image.source="https://github.com/gautada/n8n"
LABEL org.opencontainers.image.version="${IMAGE_VERSION}"
LABEL org.opencontainers.image.license="Upstream"

# ╭――――――――――――――――――――╮
# │ USER               │
# ╰――――――――――――――――――――╯
# Rename the base debian user to homepage.
# Follows the same pattern as other gautada containers.
ARG USER="${IMAGE_NAME}"
RUN /usr/sbin/usermod -l $USER debian \
 && /usr/sbin/usermod -d /home/$USER -m $USER \
 && /usr/sbin/groupmod -n $USER debian \
 && /bin/echo "$USER:$USER" | /usr/sbin/chpasswd

# ╭――――――――――――――――――――╮
# │ PACKAGES           │
# ╰――――――――――――――――――――╯
# Install build dependencies and Node.js 22 via NodeSource.
# - git: required to clone the homepage source at build time
# - jq: required at runtime by version.sh and latest.sh health scripts
# - curl: already in base; used by NodeSource setup + latest.sh
# - nodejs (22.x): runtime and build tool for homepage (Next.js app)
# - corepack: bundled with Node 22; provides pnpm without a separate install
# hadolint ignore=DL3008
RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 \
 && apt-get upgrade --yes \
 && curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
 && apt-get install -y --no-install-recommends nodejs \
 && corepack enable \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/* \
 && echo "n8n@${IMAGE_VERSION}" \
 && npm install "n8n@${IMAGE_VERSION}" -g \
 && ln -fsv /mnt/volumes/data/ /home/$USER/.n8n

# ╭――――――――――――――――――――╮
# │ BACKUP             │
# ╰――――――――――――――――――――╯
# COPY backup /etc/container/backup

# ╭――――――――――――――――――――╮
# │ ENTRYPOINT         │
# ╰――――――――――――――――――――╯
COPY etc/services.d/n8n/run /etc/services.d/n8n/run

# ╭――――――――――――――――――――╮
# │ VERSION            │
# ╰――――――――――――――――――――╯
COPY ./usr/bin/container-version /usr/bin/container-version
COPY ./usr/bin/container-latest /usr/bin/container-latest

# ╭――――――――――――――――――――╮
# │ APPLICATION        │
# ╰――――――――――――――――――――╯
# EXPOSE 8080/tcp
# WORKDIR /home/$USER
