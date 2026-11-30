FROM eclipse-temurin:11-jdk AS build

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends ant \
    && rm -rf /var/lib/apt/lists/*

COPY . .
RUN ant clean dist

FROM tomcat:9.0-jdk11-openjdk-slim

RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=build /app/dist/ByStyle.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]
