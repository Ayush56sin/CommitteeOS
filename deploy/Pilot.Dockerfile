FROM node:22-bookworm-slim AS web
WORKDIR /web
COPY committee-management/package*.json ./
RUN npm ci
COPY committee-management/ ./
RUN npm run build

FROM eclipse-temurin:25-jdk-noble AS api
WORKDIR /app
COPY .mvn .mvn
COPY mvnw pom.xml ./
COPY src/main src/main
RUN ./mvnw -B -ntp -Dmaven.test.skip=true package

FROM eclipse-temurin:25-jre-noble
RUN apt-get update && apt-get install -y --no-install-recommends nginx postgresql-client apache2-utils && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=web /web/dist/committee-management/browser/ /app/web/
COPY --from=api /app/target/*.jar /app/api.jar
COPY database/baseline.sql deploy/pilot.sql deploy/pilot.sh deploy/pilot.conf ./
RUN mkdir uploads && chown 10001:10001 uploads
USER 10001:10001
RUN sed 's/__PORT__/10000/g' pilot.conf > /tmp/test.conf && nginx -t -c /tmp/test.conf
ENV PORT=10000 SPRING_PROFILES_ACTIVE=prod TZ=Asia/Kolkata
EXPOSE 10000
ENTRYPOINT ["sh", "/app/pilot.sh"]
