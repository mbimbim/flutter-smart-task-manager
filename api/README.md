# Smart Task Management API

## Setup Instructions

### 1. Database Setup

1. Open phpMyAdmin (usually at `http://localhost/phpmyadmin`)
2. Create a new database named `task_management_db`
3. Import the SQL file or run the queries from `database.sql`

### 2. Configuration

Edit `config/database.php` and update the database credentials:
```php
private $host = "localhost";
private $db_name = "task_management_db";
private $username = "root";      // Your MySQL username
private $password = "";          // Your MySQL password
```

### 3. API Structure

```
api/
├── config/
│   └── database.php         # Database connection configuration
├── auth/
│   ├── login.php           # POST - User login
│   └── register.php        # POST - User registration
├── tasks/
│   ├── index.php           # GET - Get all tasks
│   ├── create.php          # POST - Create new task
│   ├── update.php          # PUT - Update existing task
│   ├── delete.php          # DELETE - Delete task
│   └── sync.php            # POST - Sync offline tasks
└── database.sql            # Database schema
```

### 4. API Endpoints

#### Authentication

**Register**
- URL: `POST /api/auth/register.php`
- Body:
```json
{
    "name": "John Doe",
    "email": "john@example.com",
    "password": "123456"
}
```

**Login**
- URL: `POST /api/auth/login.php`
- Body:
```json
{
    "email": "john@example.com",
    "password": "123456"
}
```

#### Tasks

**Get All Tasks**
- URL: `GET /api/tasks/index.php?user_id=1`
- Headers: `Authorization: Bearer {token}`

**Create Task**
- URL: `POST /api/tasks/create.php`
- Headers: `Authorization: Bearer {token}`
- Body:
```json
{
    "user_id": 1,
    "title": "Complete Documentation",
    "description": "Write API documentation",
    "status": "pending"
}
```

**Update Task**
- URL: `PUT /api/tasks/update.php`
- Headers: `Authorization: Bearer {token}`
- Body:
```json
{
    "id": 1,
    "title": "Updated Title",
    "description": "Updated description",
    "status": "in_progress"
}
```

**Delete Task**
- URL: `DELETE /api/tasks/delete.php`
- Headers: `Authorization: Bearer {token}`
- Body:
```json
{
    "id": 1
}
```

**Sync Tasks**
- URL: `POST /api/tasks/sync.php`
- Headers: `Authorization: Bearer {token}`
- Body:
```json
{
    "tasks": [
        {
            "user_id": 1,
            "title": "Offline Task",
            "description": "Created offline",
            "status": "pending"
        }
    ]
}
```

### 5. Deployment

1. Copy the entire `api` folder to your web server (e.g., `htdocs` for XAMPP)
2. Update the `baseUrl` in Flutter app's `constants.dart`:
```dart
static const String baseUrl = 'http://your-server-ip/task_management_api';
```

### 6. Testing

Use Postman or any API client to test the endpoints:
1. Register a new user
2. Login with the credentials
3. Use the returned token for task operations

### 7. Security Notes

⚠️ **Important**: This is a basic implementation for development purposes.

For production, please implement:
- JWT (JSON Web Tokens) for authentication
- Password strength validation
- Rate limiting
- Input sanitization
- HTTPS/SSL encryption
- Token expiration and refresh
- SQL injection prevention (already using prepared statements)
- XSS protection
