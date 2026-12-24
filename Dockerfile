FROM eclipse-temurin:25.0.3_9-jdk-noble AS build

RUN apt-get update \
    && apt-get install -y --no-install-recommends maven \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY .mvn .mvn
COPY pom.xml pom.xml
COPY core/pom.xml core/pom.xml
COPY service/pom.xml service/pom.xml

COPY core/src core/src
COPY service/src service/src

# The tests download forms from government servers, an outage there must not block a deploy
RUN mvn package -DskipTests

FROM eclipse-temurin:25.0.3_9-jre-noble AS prod

WORKDIR /app
COPY --from=build /app/service/target/service-1.2.1-jar-with-dependencies.jar ./

# By default the JVM takes only a quarter of the container's memory for its heap. Leave the rest for memory
# the JVM uses outside of the heap, otherwise the container gets killed. Exit on running out of the heap,
# so that the container is restarted instead of running on without the thread that accepts requests.
CMD ["java", "-XX:MaxRAMPercentage=60", "-XX:+ExitOnOutOfMemoryError", "-jar", "service-1.2.1-jar-with-dependencies.jar"]
