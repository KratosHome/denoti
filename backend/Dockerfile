FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts --no-fund --no-audit
COPY tsconfig.json ./
COPY src/ src/
RUN npm run build && npm prune --omit=dev --ignore-scripts --no-fund --no-audit

FROM node:22-bookworm-slim
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app/node_modules node_modules/
COPY --from=build /app/dist/src dist/src/
COPY package.json ./
COPY migrations/ migrations/
USER node
CMD ["sh", "-ec", "node dist/src/cli.js migrate && exec node dist/src/main.js"]
