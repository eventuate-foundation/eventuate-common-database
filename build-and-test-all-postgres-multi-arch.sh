#! /bin/bash -e

export DATABASE=postgres-multi-arch

./_build-and-test-all.sh postgresMultiArch "$@"

./gradlew vanillapostgresComposeUp vanillapostgresComposeDown
