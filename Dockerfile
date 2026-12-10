# Multi-stage build: npm only lives in the builder stage
FROM node:26-alpine AS builder

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci --omit=dev --no-audit --no-fund

# Production stage
FROM node:26-alpine AS production

ENV NODE_ENV=production

# - Upgrade alpine packages to avoid possible os vulnerabilities
# - Tini for Handling Kernel Signals https://github.com/krallin/tini
#   https://github.com/nodejs/docker-node/blob/master/docs/BestPractices.md#handling-kernel-signals
# - npm is not needed at runtime; removing it drops the CVEs of its bundled dependencies
RUN apk --no-cache upgrade && \
    apk add --no-cache tini && \
    rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx

USER node

WORKDIR /home/node/arena

COPY --from=builder --chown=node:node /app/node_modules ./node_modules

COPY --chown=node:node ./package.json ./index.js ./

EXPOSE 4567

ENTRYPOINT ["/sbin/tini", "--"]
CMD ["node", "index.js"]
