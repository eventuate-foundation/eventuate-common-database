#! /bin/bash

export TERM=dumb

USE_EXISTING=

set -e

VARIANT=${1?"usage: $0 <variant> [--clean] [--use-existing]"}
shift
# Capitalised without Bash 4's ${VARIANT^}, so that it works with macOS's Bash 3.2
VARIANT_TASK=test$(echo "${VARIANT:0:1}" | tr '[:lower:]' '[:upper:]')${VARIANT:1}

GRADLE_OPTS=""

if [ "$1" = "--clean" ] ; then
  GRADLE_OPTS="clean"
  shift
fi
if [ "$1" = "--use-existing" ] ; then
  USE_EXISTING=true
  shift
fi

function gradlew() {
  local gradle_properties=(-P "dbIdUsed=${DB_ID_USED:-false}" -P "useDbId=${USE_DB_ID:-false}")
  if [ -n "$EVENTUATE_OUTBOX_ID" ] ; then
      gradle_properties+=(-P "eventuateOutboxId=$EVENTUATE_OUTBOX_ID")
  fi
  ./gradlew "${gradle_properties[@]}" \
  -P "useJsonPayloadAndHeaders=${USE_JSON_PAYLOAD_AND_HEADERS:-false}" "$@"
}

function dockerCompose() {
  gradlew -P removeContainers=true "${VARIANT}Compose${1}"
}

function dockerUp() {
  echo "DOCKER UP WITH USE_DB_ID=$USE_DB_ID DB_ID_USED=$DB_ID_USED"
  dockerCompose "Up"
}
function dockerDown() {
  dockerCompose "Down"
  # > Container 2ca5624f08b1e87c83379db571567aeb31c164634fe87faa5b980f1cdeb522b0 of mysql8_1 is not running. Logs:
  sleep 5
}

function testJdbc() {
  dockerUp
  echo "RUNNING TESTS WITH USE_DB_ID=$USE_DB_ID DB_ID_USED=$DB_ID_USED"
#  gradlew :eventuate-common-spring-jdbc:cleanTest :eventuate-common-spring-jdbc:test

  dockerDown
}

if [ -z "$USE_EXISTING" ]; then
 dockerDown
fi

./gradlew ${GRADLE_OPTS} testClasses


unset USE_DB_ID
unset DB_ID_USED

echo ""
echo "==== TESTING REGULAR DATABASE"
echo ""

dockerUp
echo "RUNNING TESTS WITH USE_DB_ID=$USE_DB_ID DB_ID_USED=$DB_ID_USED"
gradlew build -x test "$VARIANT_TASK"
dockerDown

export USE_DB_ID=true
export DB_ID_USED=true

echo ""
echo "==== TESTING DATABASE WITH DBID WITH APPLICATION ID GENERATION"
echo ""

testJdbc

export EVENTUATE_OUTBOX_ID=1


echo ""
echo "==== TESTING DATABASE WITH DBID WITH DATABASE ID GENERATION"
echo ""

testJdbc

echo ""
echo "==== TESTING DBID MIGRATION"
echo ""

unset USE_DB_ID
dockerUp
./migration/db-id/migration.sh --local
testJdbc

echo ""
echo "==== TESTING DATABASE WITH JSON SUPPORT"
echo ""

unset DB_ID_USED
unset EVENTUATE_OUTBOX_ID
export USE_JSON_PAYLOAD_AND_HEADERS=true
testJdbc
