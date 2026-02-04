<?php
require_once '../config/database.php';

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Method not allowed"
    ]);
    exit();
}

$database = new Database();
$db = $database->getConnection();

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (empty($data->user_id) || empty($data->title) || empty($data->description)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "User ID, title, and description are required"
    ]);
    exit();
}

$status = isset($data->status) ? $data->status : 'pending';

try {
    $query = "INSERT INTO tasks (user_id, title, description, status, is_synced) 
              VALUES (:user_id, :title, :description, :status, 1)";
    
    $stmt = $db->prepare($query);
    
    $stmt->bindParam(":user_id", $data->user_id);
    $stmt->bindParam(":title", $data->title);
    $stmt->bindParam(":description", $data->description);
    $stmt->bindParam(":status", $status);

    if ($stmt->execute()) {
        $task_id = $db->lastInsertId();
        
        // Get the created task
        $select_query = "SELECT id, user_id, title, description, status, created_at, updated_at, is_synced 
                        FROM tasks WHERE id = :id";
        $select_stmt = $db->prepare($select_query);
        $select_stmt->bindParam(":id", $task_id);
        $select_stmt->execute();
        
        $task = $select_stmt->fetch(PDO::FETCH_ASSOC);

        http_response_code(201);
        echo json_encode([
            "success" => true,
            "message" => "Task created successfully",
            "data" => [
                "id" => (int)$task['id'],
                "user_id" => (int)$task['user_id'],
                "title" => $task['title'],
                "description" => $task['description'],
                "status" => $task['status'],
                "created_at" => $task['created_at'],
                "updated_at" => $task['updated_at'],
                "is_synced" => (int)$task['is_synced']
            ]
        ]);
    } else {
        http_response_code(500);
        echo json_encode([
            "success" => false,
            "message" => "Failed to create task"
        ]);
    }
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Failed to create task: " . $e->getMessage()
    ]);
}
?>
