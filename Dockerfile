FROM gradle:9.5.0-jdk25@sha256:03305b464e024b29cfaad1c4a41fed61d06d15453176d2180f65bd4358b789a6 AS build

WORKDIR /app
COPY --chown=gradle:gradle build.gradle settings.gradle ./
RUN printf 'allprojects { tasks.register("resolveDependencies") { doLast { configurations.findAll { it.canBeResolved }.each { conf -> try { conf.resolve() } catch (Exception e) { logger.warn("Skipping {}: {}", conf.name, e.message) } } } } }\n' > /tmp/init.gradle \
    && gradle --no-daemon -I /tmp/init.gradle resolveDependencies \
    && rm -f /tmp/init.gradle
COPY --chown=gradle:gradle . /app
RUN gradle -i --stacktrace clean build shadowJar

FROM eclipse-temurin:27_35-jdk@sha256:473d02d477a8152a05dc42fde10b965754f1863d45e586a97763ef298965c48b

WORKDIR /opt/analyzer
COPY bin/run.sh bin/run.sh
COPY --from=build /app/build/libs/java-analyzer.jar .

ENTRYPOINT ["sh", "/opt/analyzer/bin/run.sh"]
