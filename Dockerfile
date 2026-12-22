# Etapa 1: compilar con Java 21
FROM eclipse-temurin:21-jdk AS build
WORKDIR /app

COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN chmod +x mvnw && ./mvnw -B dependency:go-offline

COPY src/ src/
RUN ./mvnw -B clean package

# Etapa 2: ejecutar con JRE 21
FROM eclipse-temurin:21-jre
WORKDIR /app

RUN groupadd --system app && \
    useradd --system --gid app app

COPY --from=build --chown=app:app /app/target/*.jar app.jar

USER app
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
