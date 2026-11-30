FROM tomcat:10.1-jdk17
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
RUN rm -rf /usr/local/tomcat/webapps/*
RUN curl -L -f -o /usr/local/tomcat/webapps/ROOT.war "https://github.com/andresiti2424-oss/Bystyle/releases/download/v1.0.1/ByStyle.war"
EXPOSE 8080
CMD ["catalina.sh", "run"]
