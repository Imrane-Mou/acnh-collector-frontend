# ---------- Stage 1: build ----------
FROM node:18-alpine AS build

WORKDIR /app

# Build-time argument for the backend API URL.
# Defaults to /api/ so dev/test builds work; CI overrides this.
ARG VUE_APP_API=/api/
ENV VUE_APP_API=$VUE_APP_API

# Install dependencies first (layer cache trick, same idea as backend)
COPY package.json package-lock.json ./
RUN npm ci

# Copy the rest of the project and build
COPY . .
RUN NODE_OPTIONS=--openssl-legacy-provider npm run build

# ---------- Stage 2: runtime ----------
FROM nginx:alpine

# Replace nginx's default static files with our built Vue app
COPY --from=build /app/dist /usr/share/nginx/html

# nginx:alpine already has a default config that serves /usr/share/nginx/html on port 80
EXPOSE 80