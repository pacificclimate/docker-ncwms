FROM tomcat:9.0.124-jdk11-temurin-noble
LABEL maintainer="James Hiebert <hiebert@uvic.ca>"

# Add Tomcat User/Group
ARG RUN_USER=tomcat
ARG RUN_GROUP=tomcat
RUN groupadd -r ${RUN_GROUP} && \
    useradd -g ${RUN_GROUP} -d ${CATALINA_HOME} -s /bin/bash ${RUN_USER} && \
    chown -R tomcat:tomcat $CATALINA_HOME && \
    mkdir -p /usr/local/tomcat/.ncWMS2 && \
    chown tomcat:tomcat /usr/local/tomcat/.ncWMS2
USER ${RUN_USER}

# Download and unpack the full EPSG geodetic dataset
ADD --chown=tomcat:tomcat \
    https://repo1.maven.org/maven2/org/apache/sis/non-free/sis-embedded-data/1.0/sis-embedded-data-1.0.jar \
    ./sis-embedded-data-1.0.jar
RUN jar xf sis-embedded-data-1.0.jar && \
    rm sis-embedded-data-1.0.jar
# Unpacking the jar creates a *directory* called SIS_DATA containing the dataset.
# The *env variable* SIS_DATA tells ncWMS where to find it.
ENV SIS_DATA=/usr/local/tomcat/SIS_DATA

# Download the ncWMS 2.5.2 release.
ADD --chown=tomcat:tomcat \
    https://github.com/Reading-eScience-Centre/ncwms/releases/download/ncwms-2.5.2/ncWMS2.war \
    $CATALINA_HOME/webapps/ncWMS.war

EXPOSE 8080
