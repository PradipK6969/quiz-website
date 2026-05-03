# Step 1: Build the project using Maven
FROM maven:3.8.5-openjdk-17 AS build
COPY . .
RUN mvn clean package -DskipTests

# Step 2: Run the project using Tomcat
FROM tomcat:9.0-jdk17-openjdk-slim
# Remove default Tomcat apps
RUN rm -rf /usr/local/tomcat/webapps/*
# Copy our built .war file from the build stage to Tomcat's webapps folder
COPY --from=build /target/quiz-website.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]