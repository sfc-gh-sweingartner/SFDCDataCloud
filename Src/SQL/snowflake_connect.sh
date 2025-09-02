#!/bin/bash
# Snowflake Connection Helper Script
# Usage: ./snowflake_connect.sh [optional_sql_file]

# Set up secure connection (if using key-pair auth)
if [ -z "$SNOWSQL_PRIVATE_KEY_PASSPHRASE" ] && [ -f "$HOME/.secrets/snowflake_passphrase.txt" ]; then
    export SNOWSQL_PRIVATE_KEY_PASSPHRASE=$(cat "$HOME/.secrets/snowflake_passphrase.txt")
fi

# Connection parameters (override via env vars if set)
ACCOUNT="${ACCOUNT:-YOUR_ACCOUNT_IDENTIFIER}"
USER="${USER:-YOUR_SERVICE_USER}"
ROLE="${ROLE:-ACCOUNTADMIN}"
WAREHOUSE="${WAREHOUSE:-MYWH}"
PRIVATE_KEY_PATH="${PRIVATE_KEY_PATH:-~/.ssh/rsa_key.p8}"

# Check if SQL file argument provided
if [ $# -eq 1 ]; then
    echo "Executing SQL file: $1"
    if [ -n "$SNOWSQL_PRIVATE_KEY_PASSPHRASE" ] && [ -f "$PRIVATE_KEY_PATH" ]; then
        snowsql -a $ACCOUNT -u $USER -r $ROLE -w $WAREHOUSE \
                --private-key-path $PRIVATE_KEY_PATH \
                -f "$1"
    else
        snowsql -a $ACCOUNT -u $USER -r $ROLE -w $WAREHOUSE \
                -f "$1"
    fi
elif [ $# -eq 2 ] && [ "$1" = "-q" ]; then
    echo "Executing query: $2"
    if [ -n "$SNOWSQL_PRIVATE_KEY_PASSPHRASE" ] && [ -f "$PRIVATE_KEY_PATH" ]; then
        snowsql -a $ACCOUNT -u $USER -r $ROLE -w $WAREHOUSE \
                --private-key-path $PRIVATE_KEY_PATH \
                -q "$2"
    else
        snowsql -a $ACCOUNT -u $USER -r $ROLE -w $WAREHOUSE \
                -q "$2"
    fi
else
    echo "Starting interactive Snowflake session..."
    if [ -n "$SNOWSQL_PRIVATE_KEY_PASSPHRASE" ] && [ -f "$PRIVATE_KEY_PATH" ]; then
        snowsql -a $ACCOUNT -u $USER -r $ROLE -w $WAREHOUSE \
                --private-key-path $PRIVATE_KEY_PATH
    else
        snowsql -a $ACCOUNT -u $USER -r $ROLE -w $WAREHOUSE
    fi
fi
