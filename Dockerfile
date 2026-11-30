FROM eclipse-temurin:11-jdk AS build

WORKDIR /app
COPY . .

RUN set -e && \
    SRC_DIR=$(dirname "$(find . -name 'Conexion.java' | head -n 1)") && \
    ROOT_SRC=$(echo "$SRC_DIR" | sed 's|/Conexion$||') && \
    WEB_DIR=$(dirname "$(find . -name 'index.jsp' | head -n 1)") && \
    mkdir -p /war_build/WEB-INF/classes /war_build/WEB-INF/lib && \
    find "$ROOT_SRC" -name "*.java" > /sources.txt && \
    CP=$(find . -name "*.jar" | tr '\n' ':') && \
    javac -cp "$CP" -d /war_build/WEB-INF/classes @"${SRC_DIR:+/sources.txt}" && \
    find . -name "*.jar" -exec cp {} /war_build/WEB-INF/lib/ \; && \
    cp -r "$WEB_DIR"/* /war_build/ && \
    jar -cf /ByStyle.war -C /war_build .

FROM tomcat:9.0-jdk11-openjdk-slim

RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /ByStyle.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]
