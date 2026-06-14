# STAGE 1: Build Flutter Web app
FROM debian:stable-slim as build

# Install required dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        curl \
        git \
        unzip \
        xz-utils \
        zip \
        libglu1-mesa \
        ca-certificates && \
    rm -rf /var/lib/apt/lists/*


# Install Flutter SDK
RUN git clone --branch stable --depth 1 https://github.com/flutter/flutter.git /opt/flutter

# Add Flutter to PATH
ENV PATH="/opt/flutter/bin:/opt/flutter/bin/cache/dart-sdk/bin:$PATH"

# Pre-cache Flutter for web
RUN flutter doctor && \
    flutter config --enable-web && \
    flutter precache

# Set working directory and copy project
WORKDIR /app
COPY . .

# Get dependencies and build web app
RUN flutter pub get && flutter build web

# STAGE 2: Serve with NGINX
FROM nginx:alpine

# Copy custom nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy Flutter build output
COPY --from=build /app/build/web /usr/share/nginx/html

# Expose port
EXPOSE 8085

# Start NGINX
CMD ["nginx", "-g", "daemon off;"]
