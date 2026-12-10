# syntax=docker/dockerfile:1

# Dependencies are pure JavaScript, so build once on the build platform
# and copy the result into every target platform image.
FROM --platform=$BUILDPLATFORM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY tsconfig.json ./
COPY src ./src
RUN npm run build && npm prune --omit=dev

FROM node:22-alpine
ENV NODE_ENV=production \
	CHOKIDAR_USEPOLLING=true \
	CHOKIDAR_INTERVAL=500
WORKDIR /app
COPY --from=build /app/package.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/build ./build
USER node
CMD ["node", "--enable-source-maps", "build/main.js"]
