#! /bin/bash

export DATABASE=mssql
export SPRING_PROFILES_ACTIVE=mssql

./_build-and-test-all.sh mssql "$@"