# 📱 Smart Task Management App

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.4.3-02569B?style=for-the-badge&logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.0-0175C2?style=for-the-badge&logo=dart" alt="Dart">
  <img src="https://img.shields.io/badge/PHP-8.0-777BB4?style=for-the-badge&logo=php" alt="PHP">
  <img src="https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql" alt="MySQL">
</p>

> Aplikasi manajemen tugas modern dengan **Clean Architecture**, **BLoC**, **Offline Mode**, dan **Dark Theme**.

Proyek ini saya gunakan sebagai **portfolio pribadi** untuk menunjukkan kemampuan **Full-stack Mobile Development** (Flutter + PHP + MySQL) dengan arsitektur yang rapi dan scalable.

## ✨ Fitur Utama

- 🔐 **Authentication** - Login & Register dengan MySQL
- 📝 **CRUD Tasks** - Create, Read, Update, Delete tasks
- 🎯 **Task Status** - Pending, In Progress, Done
- 💾 **Offline Mode** - Bekerja tanpa internet dengan Hive
- 🔄 **Auto Sync** - Sinkronisasi otomatis ke server
- 🌙 **Dark Mode** - Theme gelap yang nyaman
- 🎨 **Modern UI** - Material Design 3
- 🏗️ **Clean Architecture** - Kode yang terstruktur dan maintainable

## 📸 Screenshots

Simpan screenshot UI ke folder `assets/screenshots` dengan nama file berikut (bisa kamu ganti nanti):

- `assets/screenshots/login.png`
- `assets/screenshots/home.png`

Setelah file tersebut ada, README ini akan menampilkan gambar secara otomatis:

![Register Screen](assets/screenshots/register.png)
![Login Screen](assets/screenshots/login.png)
![Home Screen](assets/screenshots/home.png)
![Add Task Screen](assets/screenshots/addtask.png)
![Dark Mode Screen](assets/screenshots/darkmode.png)


## 🏗️ Arsitektur

```
📦 Smart Task Manager
├─ 🎨 Presentation Layer (BLoC)
├─ 💼 Domain Layer (Use Cases)
└─ 🗄️ Data Layer (Repository, API, Hive)
```

**Tech Stack:**
- **State Management:** BLoC + Equatable
- **Dependency Injection:** GetIt
- **Network:** Dio + Connectivity Plus
- **Local Database:** Hive
- **Backend:** PHP + MySQL
- **Architecture:** Clean Architecture

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (≥3.4.3)
- Dart SDK (≥3.0)
- XAMPP/WAMP (PHP & MySQL)
- Android Studio / VS Code

### 1. Setup Database

```sql
-- Buat database
CREATE DATABASE task_management_db;

-- Import file
-- Import: api/database.sql di phpMyAdmin
```

### 2. Setup API

```bash
# Copy folder api ke web server
# XAMPP: C:\xampp\htdocs\task_management_api
# WAMP: C:\wamp\www\task_management_api

# Edit api/config/database.php
# Sesuaikan username & password MySQL
```

### 3. Setup Flutter App

```bash
# Clone repository
cd stm

# Install dependencies
flutter pub get

# Generate Hive adapters
flutter pub run build_runner build --delete-conflicting-outputs

# Update API URL di lib/core/utils/constants.dart
# const String baseUrl = 'http://localhost/task_management_api';

# Run app
flutter run
```

## 📖 Dokumentasi Lengkap

- 📋 [Project Documentation](PROJECT_DOCUMENTATION.md) - Setup & penggunaan lengkap
- 📁 [File List](FILE_LIST.md) - Daftar semua file yang dibuat
- 🔌 [API Documentation](api/README.md) - API endpoints & testing

## 🗄️ Database Schema

### Table: `users`
| Field | Type | Description |
|-------|------|-------------|
| id | INT | Primary Key |
| name | VARCHAR(100) | Nama user |
| email | VARCHAR(100) | Email (unique) |
| password | VARCHAR(255) | Hashed password |

### Table: `tasks`
| Field | Type | Description |
|-------|------|-------------|
| id | INT | Primary Key |
| user_id | INT | Foreign Key (users) |
| title | VARCHAR(200) | Judul task |
| description | TEXT | Deskripsi task |
| status | ENUM | pending/in_progress/done |
| is_synced | TINYINT | Status sinkronisasi |

## 🎯 API Endpoints

### Authentication
```
POST /api/auth/register.php  - Register user baru
POST /api/auth/login.php     - Login user
```

### Tasks
```
GET    /api/tasks/index.php   - Get all tasks
POST   /api/tasks/create.php  - Create task
PUT    /api/tasks/update.php  - Update task
DELETE /api/tasks/delete.php  - Delete task
POST   /api/tasks/sync.php    - Sync offline tasks
```

## 📦 Dependencies

### Flutter Packages
```yaml
flutter_bloc: ^8.1.3      # State management
dio: ^5.4.0               # HTTP client
hive: ^2.2.3              # Local database
get_it: ^7.6.4            # Dependency injection
google_fonts: ^6.1.0      # Custom fonts
connectivity_plus: ^5.0.2  # Network status
```

## 🎨 UI Features

- ✅ Responsive layout
- ✅ Material Design 3
- ✅ Custom color scheme
- ✅ Smooth animations
- ✅ Google Fonts (Poppins)
- ✅ Dark mode support
- ✅ Empty states
- ✅ Loading indicators
- ✅ Error handling

## 🔒 Security

**Implemented:**
- ✅ Password hashing (bcrypt)
- ✅ Prepared statements (SQL injection prevention)
- ✅ CORS headers

**For Production:**
- ⚠️ Implement JWT
- ⚠️ HTTPS/SSL
- ⚠️ Rate limiting
- ⚠️ Input validation

## 🧪 Testing

```bash
# Test API (Postman/Insomnia)
1. Register user
2. Login
3. Create task
4. Get tasks
5. Update task
6. Delete task

# Test Flutter
flutter test
```

## 📱 Build Release

```bash
# Android
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# iOS
flutter build ios --release
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📝 License

This project is licensed under the **MIT License** - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**[Your Name]**  
Full-stack Mobile Developer (Flutter, PHP, MySQL)

## 🙏 Acknowledgments

- Flutter Team
- BLoC Library
- Clean Architecture principles
- Material Design 3

---

<p align="center">Made with ❤️ using Flutter</p>

