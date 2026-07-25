# Build stage
FROM maven:3.9.6-eclipse-temurin-21-alpine AS build
WORKDIR /app

# Copy pom.xml and download dependencies to leverage Docker cache
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy the source code and build the application
COPY src ./src
RUN mvn clean package -DskipTests

# Run stage
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Copy the built jar from the build stage (using wildcard to support version changes)
COPY --from=build /app/target/*.jar app.jar

# Render exposes PORT as an environment variable
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
