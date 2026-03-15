# Aras Innovator Installer

Place the Aras Innovator installer in this directory before building the Docker image.

## Required file

```
aras/setup/InnovatorSetup.msi
```

## How to download

1. Go to **https://www.aras.com/community** and create a free account
2. Navigate to **Downloads** section
3. Download **Aras Innovator Community Edition** (version 2023 or latest)
4. Rename the installer to `InnovatorSetup.msi` and place it here

> **Note:** The MSI file is excluded from Git via `.gitignore` because it is
> proprietary software (~1 GB). Each developer must download it independently.

## Version compatibility

| Aras Version | .NET Required       | SQL Server          |
|-------------|---------------------|---------------------|
| 2023        | ASP.NET Core 6.0    | 2019 / 2022         |
| 2024        | ASP.NET Core 8.0    | 2019 / 2022         |
| 12.x SP16   | .NET Framework 4.7.2| 2017 / 2019 / 2022  |
