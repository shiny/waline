# Build the Waline server from local source so the JWT-anonymous
# legacy-token fix is included. Build context is the repo root.
#
# Mirrors packages/server/Dockerfile (the upstream known-good flavour)
# but installs from our packages/server source instead of from npm.
# Uses npm + debian-slim because sqlite3's native binding does not
# resolve through pnpm's symlink layout under Alpine/musl.

FROM node:lts-slim AS build
WORKDIR /app
ENV NODE_ENV="production"

COPY packages/server/ ./

RUN npm install --omit=dev --silent

FROM node:lts-slim AS runtime
WORKDIR /app
ENV TZ="Asia/Shanghai"
ENV NODE_ENV="production"
COPY --from=build /app .
EXPOSE 8360
CMD ["node", "vanilla.js"]
