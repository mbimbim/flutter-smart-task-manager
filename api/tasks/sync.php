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

if (empty($data->tasks) || !is_array($data->tasks)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Tasks array is required"
    ]);
    exit();
}

$synced_tasks = [];

try {
    $db->beginTransaction();

    foreach ($data->tasks as $task) {
        if (!empty($task->id)) {
            // Update existing task
            $query = "UPDATE tasks 
                     SET title = :title, 
                         description = :description, 
                         status = :status,
                         is_synced = 1
                     WHERE id = :id";
            
            $stmt = $db->prepare($query);
            $stmt->bindParam(":id", $task->id);
            $stmt->bindParam(":title", $task->title);
            $stmt->bindParam(":description", $task->description);
            $stmt->bindParam(":status", $task->status);
            $stmt->execute();

            $task_id = $task->id;
        } else {
            // Create new task
            $query = "INSERT INTO tasks (user_id, title, description, status, is_synced) 
                     VALUES (:user_id, :title, :description, :status, 1)";
            
            $stmt = $db->prepare($query);
            $stmt->bindParam(":user_id", $task->user_id);
            $stmt->bindParam(":title", $task->title);
            $stmt->bindParam(":description", $task->description);
            $stmt->bindParam(":status", $task->status);
            $stmt->execute();

            $task_id = $db->lastInsertId();
        }

        // Get the synced task
        $select_query = "SELECT id, user_id, title, description, status, created_at, updated_at, is_synced 
                        FROM tasks WHERE id = :id";
        $select_stmt = $db->prepare($select_query);
        $select_stmt->bindParam(":id", $task_id);
        $select_stmt->execute();
        
        $synced_task = $select_stmt->fetch(PDO::FETCH_ASSOC);
        
        $synced_tasks[] = [
            "id" => (int)$synced_task['id'],
            "user_id" => (int)$synced_task['user_id'],
            "title" => $synced_task['title'],
            "description" => $synced_task['description'],
            "status" => $synced_task['status'],
            "created_at" => $synced_task['created_at'],
            "updated_at" => $synced_task['updated_at'],
            "is_synced" => (int)$synced_task['is_synced']
        ];
    }

    $db->commit();

    http_response_code(200);
    echo json_encode([
        "success" => true,
        "message" => "Tasks synced successfully",
        "data" => $synced_tasks
    ]);
} catch (PDOException $e) {
    $db->rollBack();
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Failed to sync tasks: " . $e->getMessage()
    ]);
}
?>
