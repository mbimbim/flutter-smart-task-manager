# Smart Task Management App

## 📱 Overview
Smart Task Management App adalah aplikasi manajemen tugas yang dibangun dengan Flutter menggunakan **Clean Architecture**, **BLoC** untuk state management, **MySQL** untuk database server, dan **Hive** untuk penyimpanan lokal offline.

## ✨ Fitur Lengkap

### 1. Authentication
- ✅ Login dengan email dan password
- ✅ Register akun baru
- ✅ Logout
- ✅ Persistent login (auto-login)

### 2. Task Management (CRUD)
- ✅ Create - Tambah task baru
- ✅ Read - Lihat semua tasks
- ✅ Update - Edit task yang ada
- ✅ Delete - Hapus task

### 3. Task Status
- ✅ Pending
- ✅ In Progress
- ✅ Done
- ✅ Filter tasks berdasarkan status
- ✅ Quick status change dari card

### 4. Offline Mode
- ✅ Penyimpanan lokal dengan Hive
- ✅ Bekerja tanpa koneksi internet
- ✅ Auto-save ke local database
- ✅ Indicator untuk task yang belum tersinkronisasi

### 5. Sync to API
- ✅ Sync manual dengan tombol sync
- ✅ Auto-sync saat ada koneksi
- ✅ Sync unsynced tasks otomatis

### 6. Dark Mode
- ✅ Toggle dark/light theme
- ✅ Persistent theme preference
- ✅ Modern UI design

## 🏗️ Arsitektur

### Clean Architecture
```
lib/
├── core/
│   ├── error/              # Error handling
│   ├── network/            # Network info
│   ├── theme/              # App themes
│   └── utils/              # Constants, colors, strings
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/    # Remote & Local data sources
│   │   │   ├── models/         # User model
│   │   │   └── repositories/   # Repository implementation
│   │   ├── domain/
│   │   │   ├── repositories/   # Repository interface
│   │   │   └── usecases/       # Login, Register, Logout
│   │   └── presentation/
│   │       ├── bloc/           # AuthBloc, Events, States
│   │       └── pages/          # Login, Register pages
│   ├── tasks/
│   │   ├── data/
│   │   │   ├── datasources/    # Task remote & local sources
│   │   │   ├── models/         # Task model
│   │   │   └── repositories/   # Repository implementation
│   │   ├── domain/
│   │   │   ├── repositories/   # Repository interface
│   │   │   └── usecases/       # CRUD & Sync usecases
│   │   └── presentation/
│   │       ├── bloc/           # TaskBloc, Events, States
│   │       ├── pages/          # Home page
│   │       └── widgets/        # Task card, Add/Edit dialog
│   └── theme/
│       └── presentation/
│           └── bloc/           # ThemeBloc
└── injection_container.dart    # Dependency Injection
```

## 🗄️ Database Structure

### MySQL Tables

#### Table: `users`
```sql
- id (INT, PRIMARY KEY, AUTO_INCREMENT)
- name (VARCHAR 100)
- email (VARCHAR 100, UNIQUE)
- password (VARCHAR 255)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

#### Table: `tasks`
```sql
- id (INT, PRIMARY KEY, AUTO_INCREMENT)
- user_id (INT, FOREIGN KEY -> users.id)
- title (VARCHAR 200)
- description (TEXT)
- status (ENUM: 'pending', 'in_progress', 'done')
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
- is_synced (TINYINT)
```

## 🚀 Setup & Installation

### Prerequisites
- Flutter SDK (3.4.3 or higher)
- Dart SDK
- XAMPP/WAMP/MAMP (untuk PHP & MySQL)
- Android Studio / VS Code

### Step 1: Setup Database

1. Start XAMPP/WAMP (Apache & MySQL)
2. Buka phpMyAdmin: `http://localhost/phpmyadmin`
3. Buat database baru: `task_management_db`
4. Import SQL file:
   ```
   File > Import > Choose api/database.sql
   ```
   
   Atau jalankan query berikut:
   ```sql
   CREATE DATABASE IF NOT EXISTS task_management_db;
   USE task_management_db;
   
   CREATE TABLE IF NOT EXISTS users (
       id INT AUTO_INCREMENT PRIMARY KEY,
       name VARCHAR(100) NOT NULL,
       email VARCHAR(100) NOT NULL UNIQUE,
       password VARCHAR(255) NOT NULL,
       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
       updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
   );
   
   CREATE TABLE IF NOT EXISTS tasks (
       id INT AUTO_INCREMENT PRIMARY KEY,
       user_id INT NOT NULL,
       title VARCHAR(200) NOT NULL,
       description TEXT,
       status ENUM('pending', 'in_progress', 'done') DEFAULT 'pending',
       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
       updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
       is_synced TINYINT(1) DEFAULT 0,
       FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
   );
   ```

### Step 2: Setup API

1. Copy folder `api` ke direktori web server:
   - XAMPP: `C:\xampp\htdocs\task_management_api`
   - WAMP: `C:\wamp\www\task_management_api`

2. Edit `api/config/database.php` sesuai konfigurasi MySQL Anda:
   ```php
   private $host = "localhost";
   private $db_name = "task_management_db";
   private $username = "root";
   private $password = "";  // password MySQL Anda
   ```

3. Test API di browser:
   ```
   http://localhost/task_management_api/auth/login.php
   ```

### Step 3: Setup Flutter App

1. Clone/Download project
2. Buka terminal di root project
3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Generate Hive adapters:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

5. Update API URL di `lib/core/utils/constants.dart`:
   ```dart
   static const String baseUrl = 'http://localhost/task_management_api';
   // Untuk testing di device fisik, ganti localhost dengan IP komputer
   // Contoh: 'http://192.168.1.100/task_management_api'
   ```

6. Run aplikasi:
   ```bash
   flutter run
   ```

## 📱 Cara Menggunakan

### 1. Register
- Buka aplikasi
- Klik "Register"
- Isi: Name, Email, Password, Confirm Password
- Klik tombol "Register"

### 2. Login
- Masukkan Email dan Password
- Klik tombol "Login"
- Aplikasi akan redirect ke Home page

### 3. Menambah Task
- Di Home page, klik tombol floating "+ Add Task"
- Isi Title, Description, pilih Status
- Klik "Save"

### 4. Mengubah Status Task
- Pada task card, klik icon status yang diinginkan:
  - ⏳ = Pending
  - ⏰ = In Progress
  - ✅ = Done

### 5. Edit Task
- Klik pada task card
- Edit informasi yang diinginkan
- Klik "Update"

### 6. Delete Task
- Klik icon "..." pada task card
- Pilih "Delete Task"
- Konfirmasi penghapusan

### 7. Filter Tasks
- Gunakan filter chips di atas list:
  - All, Pending, In Progress, Done

### 8. Sync Tasks
- Klik icon sync di AppBar
- Tasks offline akan tersinkronisasi dengan server

### 9. Dark Mode
- Klik icon "..." di AppBar
- Toggle "Dark Mode"

### 10. Logout
- Klik icon "..." di AppBar
- Pilih "Logout"

## 🔧 Troubleshooting

### Error: Connection Failed
- Pastikan XAMPP/WAMP sudah running
- Cek URL API di `constants.dart`
- Cek konfigurasi database di `database.php`
- Jika testing di device fisik, gunakan IP komputer (bukan localhost)

### Error: Hive Adapter Not Found
- Run command:
  ```bash
  flutter pub run build_runner build --delete-conflicting-outputs
  ```

### Error: Database Connection
- Cek username & password MySQL
- Pastikan database `task_management_db` sudah dibuat
- Pastikan tables sudah dibuat

## 📦 Dependencies

### Flutter Packages
```yaml
flutter_bloc: ^8.1.3          # State management
equatable: ^2.0.5             # Value comparison
get_it: ^7.6.4                # Dependency injection
dio: ^5.4.0                   # HTTP client
connectivity_plus: ^5.0.2      # Network status
hive: ^2.2.3                  # Local database
hive_flutter: ^1.1.0          # Hive for Flutter
shared_preferences: ^2.2.2     # Simple storage
crypto: ^3.0.3                # Encryption
intl: ^0.18.1                 # Internationalization
dartz: ^0.10.1                # Functional programming
google_fonts: ^6.1.0          # Custom fonts
```

## 🎨 Design Features

- Modern Material Design 3
- Responsive layout
- Smooth animations
- Custom color scheme
- Google Fonts (Poppins)
- Gradient backgrounds
- Card-based UI
- Bottom sheets & dialogs

## 🔐 Security Notes

⚠️ Ini adalah implementasi dasar untuk development. Untuk production:
- Implementasi JWT untuk authentication
- HTTPS/SSL encryption
- Token expiration & refresh
- Rate limiting
- Input validation & sanitization
- Environment variables untuk sensitive data

## 📝 License

This project is for educational purposes.

## 👨‍💻 Author

Smart Task Management Team

## 🙏 Support

Jika ada pertanyaan atau masalah, silakan buat issue di repository.
