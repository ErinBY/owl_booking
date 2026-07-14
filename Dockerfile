# ---------- 1단계: 프론트엔드 빌드 ----------
FROM node:20-alpine AS frontend
WORKDIR /app/frontend
COPY frontend/package*.json ./
RUN npm install
COPY frontend/ ./
RUN npx vite build

# ---------- 2단계: 백엔드 빌드 (프론트 산출물 포함) ----------
FROM maven:3.9-eclipse-temurin-17 AS backend
WORKDIR /app
COPY backend/pom.xml backend/pom.xml
RUN mvn -f backend/pom.xml dependency:go-offline -q
COPY backend/ backend/
COPY --from=frontend /app/frontend/dist/ backend/src/main/resources/static/
RUN mvn -f backend/pom.xml package -DskipTests -q

# ---------- 3단계: 실행 ----------
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=backend /app/backend/target/*.jar app.jar
ENV SPRING_PROFILES_ACTIVE=demo
EXPOSE 8080
ENTRYPOINT ["java","-jar","/app/app.jar"]
