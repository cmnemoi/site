FROM docker.io/library/node:26.15.1-alpine AS build
WORKDIR /site
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

# Le maître nginx tourne lui aussi sans privilèges, d'où le port 8080.
FROM docker.io/nginxinc/nginx-unprivileged:1.31-alpine
# L'image de base est souvent en retard sur les correctifs de sécurité d'Alpine.
USER root
RUN apk upgrade --no-cache
USER 101
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /site/dist /usr/share/nginx/html
