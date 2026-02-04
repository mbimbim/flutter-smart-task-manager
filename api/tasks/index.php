<?php
require_once '../config/database.php';

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Method not allowed"
    ]);
    exit();
}

$database = new Database();
$db = $database->getConnection();

// Get user_id from query parameters
$user_id = isset($_GET['user_id']) ? $_GET['user_id'] : null;

if (empty($user_id)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "User ID is required"
    ]);
    exit();
}

try {
    $query = "SELECT id, user_id, title, description, status, created_at, updated_at, is_synced 
              FROM tasks 
              WHERE user_id = :user_id 
              ORDER BY updated_at DESC";
    
    $stmt = $db->prepare($query);
    $stmt->bindParam(":user_id", $user_id);
    $stmt->execute();

    $tasks = [];
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $tasks[] = [
            "id" => (int)$row['id'],
            "user_id" => (int)$row['user_id'],
            "title" => $row['title'],
            "description" => $row['description'],
            "status" => $row['status'],
            "created_at" => $row['created_at'],
            "updated_at" => $row['updated_at'],
            "is_synced" => (int)$row['is_synced']
        ];
    }

    http_response_code(200);
    echo json_encode([
        "success" => true,
        "message" => "Tasks retrieved successfully",
        "data" => $tasks
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Failed to retrieve tasks: " . $e->getMessage()
    ]);
}
?>
