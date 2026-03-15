# Aras Innovator - Training Environment (Docker)

Môi trường training Aras Innovator chạy trên Docker. Bao gồm SQL Server 2022 (Linux container) và Aras Innovator Web App (Windows container).

---

## Yêu cầu hệ thống

| Thành phần | Phiên bản |
|-----------|-----------|
| Docker Desktop | 4.x trở lên |
| RAM | Tối thiểu 8GB (16GB khuyến nghị) |
| Disk | Tối thiểu 20GB trống |
| OS | Windows 10/11 Pro hoặc Enterprise |
| Windows Containers | Bật trong Docker Desktop |

---

## Cấu trúc project

```
Main/
├── docker-compose.yml              # Full stack (Windows containers)
├── docker-compose.sqlonly.yml      # SQL Server only (Linux containers)
├── .env.example                    # Template cấu hình
├── .gitignore
│
├── aras/
│   ├── Dockerfile                  # Windows container: IIS + Aras Innovator
│   ├── setup/
│   │   └── InnovatorSetup.msi      # ⚠️ Bạn phải tự download (xem bên dưới)
│   ├── config/
│   │   ├── InnovatorServerConfig.xml.template  # Template license
│   │   └── InnovatorServerConfig.xml           # ⚠️ Bạn phải tự tạo (không commit)
│   └── scripts/
│       ├── Configure-IIS.ps1
│       └── Configure-Aras.ps1
│
├── sql/
│   ├── Dockerfile                  # SQL Server 2022 image
│   ├── init/
│   │   └── 01_create_database.sql  # Tạo database tự động
│   └── scripts/
│       └── entrypoint.sh
│
└── scripts/
    ├── start.ps1                   # Start script (Windows)
    ├── start.sh                    # Start script (Linux/WSL)
    └── backup-db.ps1               # Backup database
```

---

## Hướng dẫn cài đặt

### Bước 1: Clone và cấu hình

```powershell
# Copy file cấu hình
Copy-Item .env.example .env

# Chỉnh sửa .env với thông tin của bạn
notepad .env
```

### Bước 2: Download Aras Innovator Installer

1. Truy cập **https://www.aras.com/community** → Đăng ký tài khoản miễn phí
2. Vào **Downloads** → Tải **Aras Innovator Community Edition**
3. Đặt file vào: `aras/setup/InnovatorSetup.msi`

### Bước 3: Cấu hình License

```powershell
# Copy template
Copy-Item aras\config\InnovatorServerConfig.xml.template aras\config\InnovatorServerConfig.xml

# Chỉnh sửa - điền license key từ tài khoản aras.com của bạn
notepad aras\config\InnovatorServerConfig.xml
```

### Bước 4: Cấu hình MAC Address cho license

Trong file `.env`, set `ARAS_MAC_ADDRESS` khớp với MAC address trong license Aras của bạn:

```env
ARAS_MAC_ADDRESS=02:42:ac:11:00:02
```

### Bước 5: Chạy Docker

#### Option A: Full stack (khuyến nghị - cần Windows Containers mode)

```powershell
# Switch Docker Desktop sang Windows Containers
# (Right-click Docker Desktop icon → Switch to Windows containers)

# Chạy
.\scripts\start.ps1

# Hoặc trực tiếp
docker-compose up -d --build
```

#### Option B: SQL Server only (Linux Containers mode)

```powershell
docker-compose -f docker-compose.sqlonly.yml up -d --build
```

### Bước 6: Kiểm tra

```
URL:      http://localhost/Innovator
Username: admin
Password: innovator
```

---

## Các lệnh thường dùng

```powershell
# Xem logs
docker-compose logs -f aras
docker-compose logs -f sqlserver

# Dừng
docker-compose down

# Dừng và xóa volumes (reset toàn bộ)
docker-compose down -v

# Rebuild image
docker-compose up -d --build --force-recreate

# Vào container SQL Server
docker exec -it aras-sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U SA -P "YourPassword"

# Vào container Aras
docker exec -it aras-innovator powershell

# Backup database
.\scripts\backup-db.ps1
```

---

## Lưu ý quan trọng

### Linux vs Windows Containers

Docker Desktop chỉ có thể chạy **một** chế độ tại một thời điểm:

| Chế độ | SQL Server | Aras Web App |
|--------|-----------|--------------|
| Linux Containers | ✅ Chạy được | ❌ Không thể |
| Windows Containers | ✅ Chạy được | ✅ Chạy được |

**Khuyến nghị:** Dùng Windows Containers để chạy toàn bộ stack.

### Image size

- SQL Server Linux: ~1.5 GB
- Aras Innovator Windows: ~13-15 GB (do Windows base image lớn)

### License MAC Address

Aras Innovator license được gắn với MAC address. Container phải có MAC address khớp với license. Cấu hình trong `docker-compose.yml`:

```yaml
networks:
  aras-net:
    mac_address: "02:42:ac:11:00:02"  # Phải khớp license
```

---

## Troubleshooting

| Lỗi | Giải pháp |
|-----|-----------|
| `License Key is Invalid` | Kiểm tra MAC address trong `.env` khớp với license |
| SQL Server không kết nối được | Chờ 30-60s sau khi start, kiểm tra healthcheck |
| Port 80 đã dùng | Đổi `ARAS_PORT` trong `.env` |
| Image build lỗi .NET | Kiểm tra kết nối internet, URL download .NET Hosting Bundle |
| `Cannot connect to Docker` | Mở Docker Desktop, đảm bảo đang chạy |

---

## Không được commit

Các file sau **không được commit** (đã có trong `.gitignore`):

- `.env` - chứa mật khẩu
- `aras/setup/InnovatorSetup.msi` - proprietary software
- `aras/config/InnovatorServerConfig.xml` - chứa license key

---

## Tài liệu tham khảo

- [Aras Community](https://www.aras.com/community)
- [Aras Innovator 2024 Platform Specifications](https://aras.com/wp-content/uploads/2024/06/Aras-Innovator-2024-Release-Platform-Specifications.pdf)
- [Aras Innovator 2024 Installation Guide](https://aras.com/wp-content/uploads/2024/06/Aras-Innovator-2024-Release-Installation-Guide.pdf)
- [Aras in Docker - Sebastian Beilmann](https://www.sebastianbeilmann.com/blog/aras-innovator-in-docker/)
