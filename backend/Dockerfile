FROM node:22-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:22-alpine AS production
ENV NODE_ENV=production
WORKDIR /app

COPY --from=build /app/build ./
RUN npm ci --omit=dev && npm cache clean --force

EXPOSE 3333
CMD ["sh", "-c", "node ace migration:run --force && node bin/server.js"]
