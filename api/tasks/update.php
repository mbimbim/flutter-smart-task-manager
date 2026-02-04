<?php
require_once '../config/database.php';

header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: PUT");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

if ($_SERVER['REQUEST_METHOD'] !== 'PUT') {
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

if (empty($data->id) || empty($data->title) || empty($data->description)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Task ID, title, and description are required"
    ]);
    exit();
}

try {
    $query = "UPDATE tasks 
              SET title = :title, 
                  description = :description, 
                  status = :status,
                  is_synced = 1
              WHERE id = :id";
    
    $stmt = $db->prepare($query);
    
    $stmt->bindParam(":id", $data->id);
    $stmt->bindParam(":title", $data->title);
    $stmt->bindParam(":description", $data->description);
    $stmt->bindParam(":status", $data->status);

    if ($stmt->execute()) {
        if ($stmt->rowCount() > 0) {
            // Get the updated task
            $select_query = "SELECT id, user_id, title, description, status, created_at, updated_at, is_synced 
                            FROM tasks WHERE id = :id";
            $select_stmt = $db->prepare($select_query);
            $select_stmt->bindParam(":id", $data->id);
            $select_stmt->execute();
            
            $task = $select_stmt->fetch(PDO::FETCH_ASSOC);

            http_response_code(200);
            echo json_encode([
                "success" => true,
                "message" => "Task updated successfully",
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
            http_response_code(404);
            echo json_encode([
                "success" => false,
                "message" => "Task not found"
            ]);
        }
    } else {
        http_response_code(500);
        echo json_encode([
            "success" => false,
            "message" => "Failed to update task"
        ]);
    }
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Failed to update task: " . $e->getMessage()
    ]);
}
?>
