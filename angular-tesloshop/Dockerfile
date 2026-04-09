# syntax=docker/dockerfile:1
# Compilar desde esta carpeta: docker build -t frontend .

ARG NODE_VERSION=20-alpine

# --- Compilar Angular (bundle de producción) ---
FROM node:${NODE_VERSION} AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY angular.json tsconfig.json tsconfig.app.json ./
COPY tailwind.config.js ./
COPY public ./public
COPY src ./src
RUN npm run build

# --- Servir estáticos con Nginx ---
FROM nginx:1.27-alpine AS production
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist/teslo-shop/browser /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
