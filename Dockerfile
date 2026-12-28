# Stage 1: Build static site
FROM hugomods/hugo:std-0.165.0@sha256:d6bedea8a37598c7fdbd24499917d4d04f6c94c1261fc9855668f68e9848d07d AS builder
WORKDIR /src

# 1. Copy themes (Largest and least frequent change)
COPY themes/ themes/

# 2. Copy configuration and structural assets
COPY config/ config/
COPY assets/ assets/
COPY layouts/ layouts/
COPY archetypes/ archetypes/

# 3. Copy static files (images, etc)
COPY static/ static/

# 4. Copy content (Most frequent changes)
COPY content/ content/

# 5. Build the site
RUN hugo --minify

# Stage 2: Serve with Nginx Alpine
FROM nginx:1.30.9-alpine@sha256:83cc137be6094da4a311e2882a048eb15d463ff06250f4c05dd611d27468bdce
COPY --from=builder /src/public /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
