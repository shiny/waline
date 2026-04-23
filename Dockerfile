# Build the Waline server from local source so the JWT-anonymous
# legacy-token fix is included. Build context is the repo root.
#
# Mirrors packages/server/Dockerfile.source-build-alpine but adjusted
# to consume packages/server from a root-level build context.

FROM node:lts-alpine AS base
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
ENV TZ="Asia/Shanghai"
WORKDIR /app

RUN apk add --no-cache bash tzdata && \
    cp /usr/share/zoneinfo/${TZ} /etc/localtime && \
    echo "${TZ}" > /etc/timezone && \
    corepack enable

COPY packages/server/ ./

FROM base AS prod-deps
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --prod

FROM base AS runtime
ENV NODE_ENV=production
COPY --from=prod-deps /app /app
EXPOSE 8360
CMD ["node", "vanilla.js"]
