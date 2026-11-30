FROM tomcat:10.1-jdk17
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
RUN rm -rf /usr/local/tomcat/webapps/*
# Reemplaza URL_DIRECTA_DEL_WAR por el enlace de descarga del asset en tu GitHub Release
RUN curl -L -o /usr/local/tomcat/webapps/ROOT.war "URL_DIRECTA_DEL_WAR"
EXPOSE 8080
CMD ["catalina.sh", "run"]
