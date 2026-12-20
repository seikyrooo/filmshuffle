FROM debian:13-slim AS flutter
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git unzip \
    && rm -rf /var/lib/apt/lists/*
RUN git clone --quiet --depth 1 --branch 3.50.2 https://github.com/flutter/flutter.git /opt/flutter
ENV PATH="/opt/flutter/bin:$PATH" CI=true
RUN flutter precache --web --no-android --no-ios --no-linux --no-macos --no-windows --no-fuchsia

FROM flutter AS source
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get --enforce-lockfile
COPY . .

FROM source AS build
ARG FIREBASE_API_KEY FIREBASE_APP_ID FIREBASE_SENDER_ID FIREBASE_PROJECT_ID
# Keeps the rendering engine on this server instead of loading it from Google.
RUN flutter build web --release --no-web-resources-cdn --no-wasm-dry-run \
        --dart-define=FIREBASE_API_KEY="$FIREBASE_API_KEY" \
        --dart-define=FIREBASE_APP_ID="$FIREBASE_APP_ID" \
        --dart-define=FIREBASE_SENDER_ID="$FIREBASE_SENDER_ID" \
        --dart-define=FIREBASE_PROJECT_ID="$FIREBASE_PROJECT_ID" \
    && rm build/web/canvaskit/*.symbols build/web/canvaskit/*/*.symbols

FROM nginx:1.28-alpine
ENV NGINX_ENTRYPOINT_LOCAL_RESOLVERS=1
COPY --chmod=755 docker/05-defaults.envsh /docker-entrypoint.d/
COPY docker/nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/build/web /usr/share/nginx/html
