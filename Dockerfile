# Install the published @waline/vercel from npm (known-good runtime
# layout — matches lizheming/waline) and overlay only the files we
# patched so the JWT-anonymous fix is included without touching the
# rest of the dependency tree.

FROM node:lts AS build
WORKDIR /app
ENV NODE_ENV="production"

RUN npm install --omit=dev --silent @waline/vercel@1.39.3

# Overlay local patches on top of the installed package.
COPY packages/server/src/logic/base.js node_modules/@waline/vercel/src/logic/base.js
COPY packages/server/src/config/middleware.js node_modules/@waline/vercel/src/config/middleware.js
COPY packages/server/src/middleware/cf-real-ip.js node_modules/@waline/vercel/src/middleware/cf-real-ip.js

FROM node:lts-slim
WORKDIR /app
ENV TZ="Asia/Shanghai"
ENV NODE_ENV="production"
COPY --from=build /app .
EXPOSE 8360
CMD ["node", "node_modules/@waline/vercel/vanilla.js"]
