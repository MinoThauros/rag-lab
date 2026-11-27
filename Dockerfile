# The chat app (API + built web UI) as one image, for the home GPU cluster: it answers with the vLLM Service there
# (QWEN_BASE_URL) and keeps documents and conversations in Supabase. Runs src/app.ts with tsx, as `npm run web:api`
# does locally; settings come from the environment (see .env.example), never from a file in the image.

FROM node:22-alpine AS web
WORKDIR /app/web
COPY web/package.json web/package-lock.json ./
RUN npm ci
COPY web ./
RUN npm run build

FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json ./
# Full install: tsx (a dev dependency) runs the TypeScript source directly. NODE_ENV=production is set after this,
# because with it npm ci skips dev dependencies and tsx would be missing.
RUN npm ci
ENV NODE_ENV=production HOST=0.0.0.0
COPY tsconfig.json ./
COPY src ./src
COPY --from=web /app/web/dist ./web/dist
USER node
EXPOSE 3100
CMD ["node_modules/.bin/tsx", "src/app.ts"]
