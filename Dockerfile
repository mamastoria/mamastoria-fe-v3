# Use a Flutter image for building
FROM ghcr.io/cirruslabs/flutter:stable AS builder

# Set working directory
WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# 2️⃣ Precache Android artifacts to avoid re-downloading every build
RUN flutter precache --android

# 2️⃣ Copy only source files
COPY lib ./lib
COPY assets ./assets
COPY android ./android
COPY build.yaml analysis_options.yaml ./

RUN dart run build_runner build --delete-conflicting-outputs
RUN flutter build apk --split-per-abi

FROM nginx:stable-alpine
WORKDIR /usr/share/nginx/html
COPY --from=builder /app/build/app/outputs/flutter-apk ./apk
EXPOSE 8080
RUN sed -i 's/80/8080/g' /etc/nginx/conf.d/default.conf
CMD ["nginx", "-g", "daemon off;"]
