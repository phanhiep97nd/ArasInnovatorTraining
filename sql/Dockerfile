# =============================================================================
# SQL Server 2022 - Linux Container
# =============================================================================
FROM mcr.microsoft.com/mssql/server:2022-latest

# Switch to root to copy init scripts
USER root

# Create init script directory
RUN mkdir -p /docker-entrypoint-initdb.d

# Copy initialization SQL scripts
COPY init/ /docker-entrypoint-initdb.d/

# Copy the entrypoint wrapper script
COPY scripts/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Switch back to mssql user for security
USER mssql

EXPOSE 1433

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
