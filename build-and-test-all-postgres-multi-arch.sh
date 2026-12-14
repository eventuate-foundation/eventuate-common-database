#! /bin/bash -e

export DATABASE=postgres-multi-arch
export SPRING_PROFILES_ACTIVE=postgres

./_build-and-test-all.sh postgresMultiArch "$@"

./gradlew vanillapostgresComposeUp vanillapostgresComposeDown
