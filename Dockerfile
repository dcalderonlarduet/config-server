# =========================
# 🏗️ Etapa 1: Build
# =========================
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app

# Copiar archivos de Maven (pom.xml primero para aprovechar cache)
COPY pom.xml ./

# Descargar dependencias antes de copiar el código (mejor caching)
RUN mvn -B dependency:go-offline

# Copiar el código fuente
COPY src ./src

# Compilar el proyecto sin ejecutar tests
RUN mvn clean package -DskipTests

# =========================
# 🚀 Etapa 2: Runtime
# =========================
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Crear usuario no-root por seguridad
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

# Copiar el jar desde la etapa de build
COPY --from=build /app/target/config-server-0.0.1-SNAPSHOT.jar app.jar

# Exponer el puerto del Config Server
EXPOSE 8888

# =========================
# ⚙️ Variables de entorno
# =========================
# Perfil por defecto (puede ser "native" o "git")
ENV SPRING_PROFILES_ACTIVE=git
ENV SERVER_PORT=8888

# Token de GitHub (se inyecta en tiempo de ejecución, no se almacena en la imagen)
# Ejemplo de uso en docker run: -e GITHUB_TOKEN=ghp_xxx
ENV GITHUB_TOKEN=""

# =========================
# 🏁 Comando de inicio
# =========================
ENTRYPOINT ["java", \
    "-XX:+UseG1GC", \
    "-XX:MaxRAMPercentage=75.0", \
    "-XX:+UseContainerSupport", \
    "-Dspring.cloud.config.server.git.password=${GITHUB_TOKEN}", \
    "-jar", "app.jar"]
