# syntax=docker/dockerfile:1
# Compilar desde esta carpeta: docker build -t backend .

ARG NODE_VERSION=20-alpine

# --- Dependencias de ejecución (capa cacheable si no cambian paquetes) ---
FROM node:${NODE_VERSION} AS deps
WORKDIR /app
ENV NPM_CONFIG_LEGACY_PEER_DEPS=true
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# --- Compilar TypeScript ---
FROM node:${NODE_VERSION} AS build
WORKDIR /app
ENV NPM_CONFIG_LEGACY_PEER_DEPS=true
COPY package.json package-lock.json ./
RUN npm ci
COPY nest-cli.json tsconfig.json tsconfig.build.json ./
COPY src ./src
RUN npm run build

# --- Imagen final de ejecución (reutiliza node_modules de producción) ---
FROM node:${NODE_VERSION} AS production
WORKDIR /app
ENV NODE_ENV=production
COPY --from=deps /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY static ./static
COPY package.json package-lock.json ./
RUN chown -R node:node /app
USER node
EXPOSE 3000
CMD ["node", "dist/main.js"]
