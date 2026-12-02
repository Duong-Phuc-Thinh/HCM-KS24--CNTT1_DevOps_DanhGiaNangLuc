# Giai đoạn 1: Build JAR bằng Gradle + JDK 17
FROM gradle:8.10.2-jdk17-alpine AS builder
WORKDIR /workspace

COPY build.gradle settings.gradle ./
COPY src ./src

RUN gradle --no-daemon bootJar

# Giai đoạn 2: Runtime gọn nhẹ chỉ với JRE 17 và user UID 1001
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

RUN addgroup -g 1001 -S appgroup \
    && adduser -u 1001 -S -G appgroup appuser

COPY --from=builder --chown=1001:1001 /workspace/build/libs/shoplite.jar /app/shoplite.jar

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

USER 1001:1001
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
