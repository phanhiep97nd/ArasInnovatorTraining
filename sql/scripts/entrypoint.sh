#!/bin/bash
# =============================================================================
# SQL Server Entrypoint - runs init scripts after server starts
# =============================================================================

# Start SQL Server in background
/opt/mssql/bin/sqlservr &
SQL_PID=$!

echo "Waiting for SQL Server to start..."
for i in $(seq 1 30); do
    /opt/mssql-tools18/bin/sqlcmd -S localhost -U SA -P "$MSSQL_SA_PASSWORD" \
        -Q "SELECT 1" -C -b > /dev/null 2>&1
    if [ $? -eq 0 ]; then
        echo "SQL Server is ready."
        break
    fi
    echo "  Attempt $i/30 - waiting 5s..."
    sleep 5
done

# Run all .sql scripts in init directory
for f in /docker-entrypoint-initdb.d/*.sql; do
    if [ -f "$f" ]; then
        echo "Running init script: $f"
        /opt/mssql-tools18/bin/sqlcmd -S localhost -U SA -P "$MSSQL_SA_PASSWORD" \
            -i "$f" -C
    fi
done

echo "SQL Server initialization complete."

# Keep SQL Server running in foreground
wait $SQL_PID
