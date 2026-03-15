# =============================================================================
# Aras Innovator - Windows Container (IIS + ASP.NET)
# =============================================================================
# REQUIRES: Docker Desktop in Windows Containers mode
#
# PREREQUISITES before building:
#   1. Download InnovatorSetup.msi from https://www.aras.com/community
#      and place it in: aras/setup/InnovatorSetup.msi
#   2. Configure your license in: aras/config/InnovatorServerConfig.xml
#
# BUILD:
#   docker-compose up -d --build
# =============================================================================

# Use Windows Server Core with IIS (LTSC 2022 recommended)
FROM mcr.microsoft.com/windows/servercore/iis:windowsservercore-ltsc2022

# Metadata
LABEL maintainer="Training Project" \
      description="Aras Innovator PLM - Training Environment" \
      version="2023"

# Build arguments
ARG SQL_SERVER_HOST=sqlserver
ARG SQL_DB_NAME=InnovatorSolution
ARG ARAS_VERSION=2023

# Set working shell to PowerShell
SHELL ["powershell", "-Command", "$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue';"]

# =============================================================================
# Step 1: Install Windows Features required by Aras Innovator
# =============================================================================
RUN Install-WindowsFeature -Name Web-Asp-Net45, Web-Net-Ext45, Web-ISAPI-Ext, \
        Web-ISAPI-Filter, Web-Default-Doc, Web-Static-Content, \
        Web-Http-Errors, Web-Http-Logging, Web-Request-Monitor, \
        Web-Windows-Auth, Web-Filtering, Web-Stat-Compression, \
        Web-Mgmt-Console -IncludeManagementTools

# =============================================================================
# Step 2: Install .NET Framework & ASP.NET Core Hosting Bundle
# =============================================================================
# .NET Framework 4.8 (usually pre-installed on Server Core 2022)
# ASP.NET Core Hosting Bundle for Aras 2023
RUN $url = 'https://download.visualstudio.microsoft.com/download/pr/b6e390f2-9e5b-4d78-aa08-d5e96d5eed4c/3e0ab79c1b9e46c5e49df35f11db1b5d/dotnet-hosting-6.0.36-win.exe'; \
    Invoke-WebRequest -Uri $url -OutFile C:\dotnet-hosting.exe; \
    Start-Process -FilePath C:\dotnet-hosting.exe -ArgumentList '/install', '/quiet', '/norestart' -Wait; \
    Remove-Item -Force C:\dotnet-hosting.exe

# =============================================================================
# Step 3: Prepare directories
# =============================================================================
RUN New-Item -ItemType Directory -Force -Path C:\Innovator; \
    New-Item -ItemType Directory -Force -Path C:\Innovator\Vault; \
    New-Item -ItemType Directory -Force -Path C:\Innovator\Logs; \
    New-Item -ItemType Directory -Force -Path C:\Setup

# =============================================================================
# Step 4: Copy installer and configuration files
# =============================================================================
# The MSI must be placed in aras/setup/ before building
COPY setup/InnovatorSetup.msi C:\Setup\InnovatorSetup.msi
COPY config/InnovatorServerConfig.xml C:\Setup\InnovatorServerConfig.xml
COPY scripts/ C:\Setup\scripts\

# =============================================================================
# Step 5: Run Aras Innovator silent installation
# =============================================================================
RUN Start-Process -FilePath 'msiexec.exe' -Wait -ArgumentList \
        '/i', 'C:\Setup\InnovatorSetup.msi', \
        '/l*v', 'C:\Setup\install.log', \
        '/qn', \
        'INSTALLDIR=C:\Innovator', \
        'DB_CREATE_NEW_OR_USE_EXISTING=0', \
        "IS_SQLSERVER_SERVER=$env:SQL_SERVER_HOST", \
        "IS_SQLSERVER_DATABASE=$env:SQL_DB_NAME", \
        'IS_SQLSERVER_USE_WIN_AUTH=0', \
        'IS_SQLSERVER_USER=innovator', \
        'IS_SQLSERVER_PASSWORD=innovator', \
        'VAULTFOLDER=C:\Innovator\Vault', \
        'WEBSITE_PORT=80'

# =============================================================================
# Step 6: Post-install configuration
# =============================================================================
RUN C:\Setup\scripts\Configure-IIS.ps1; \
    C:\Setup\scripts\Configure-Aras.ps1

# =============================================================================
# Expose port and set entrypoint
# =============================================================================
EXPOSE 80

# Start IIS
CMD ["C:\\ServiceMonitor.exe", "w3svc"]
