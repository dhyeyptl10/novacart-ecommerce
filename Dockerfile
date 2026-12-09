# ---- Build the Next.js app (frontend + API routes) ----
FROM node:22-bookworm-slim AS build
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1
COPY package.json package-lock.json ./
RUN npm ci --include=dev
COPY . .
RUN npm run build

# ---- Runtime: MongoDB + Node in one container ----
# If MONGODB_URI is set (e.g. MongoDB Atlas), the app uses it.
# Otherwise an embedded MongoDB is started and seeded on boot.
FROM mongo:7.0
COPY --from=build /usr/local/bin/node /usr/local/bin/node
WORKDIR /app
COPY --from=build /app /app
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1
EXPOSE 10000
ENTRYPOINT []
CMD ["bash", "/app/scripts/start.sh"]
