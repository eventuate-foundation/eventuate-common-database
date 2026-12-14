#! /bin/bash -e

export DATABASE=postgres-multi-arch
export SPRING_PROFILES_ACTIVE=postgres

./postgres/build-docker-postgres-multi-arch.sh
./postgres/build-docker-vanilla-postgres-multi-arch.sh

docker pull localhost:5002/eventuate-postgres:multi-arch-local-build

./_build-and-test-all.sh postgresMultiArch "$@"

./gradlew vanillapostgresComposeUp vanillapostgresComposeDown
