# syntax=docker/dockerfile:1
ARG NODE_VERSION=26.13.1

# ------------------------------------------------------------
# base: imagen común
# ------------------------------------------------------------
FROM node:${NODE_VERSION}-alpine3.24 AS base
# Node 26 en Linux necesita libatomic
RUN apk add --no-cache libatomic \
    && npm install -g yarn@1.22.22
WORKDIR /app

# ------------------------------------------------------------
# deps: TODAS las dependencias, cacheadas por capa
# ------------------------------------------------------------
FROM base AS deps
COPY package.json yarn.lock ./
RUN --mount=type=cache,target=/usr/local/share/.cache/yarn \
    yarn install --frozen-lockfile

# ------------------------------------------------------------
# dev: servidor de desarrollo de Vite con HMR
# ------------------------------------------------------------
FROM deps AS dev
ENV NODE_ENV=development
COPY . .
EXPOSE 5173
# --host 0.0.0.0 es obligatorio para que Vite sea accesible desde fuera del contenedor
CMD ["yarn", "dev", "--host", "0.0.0.0", "--port", "5173"]

# ------------------------------------------------------------
# build: genera los estáticos en dist/
# Las variables de Vite se "queman" aquí, en tiempo de build
# ------------------------------------------------------------
FROM deps AS build
ARG VITE_API_URL
ENV VITE_API_URL=${VITE_API_URL}
COPY . .
RUN yarn build

# ------------------------------------------------------------
# prod: sirve los estáticos (SPA) con "serve", sin root
# ------------------------------------------------------------
FROM base AS prod
ENV NODE_ENV=production
RUN npm install -g serve@14
COPY --from=build --chown=node:node /app/dist ./dist
USER node
EXPOSE 3000
# -s = modo SPA (redirige todas las rutas a index.html, necesario para react-router)
CMD ["serve", "-s", "dist", "-l", "3000"]