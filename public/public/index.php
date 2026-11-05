<?php
declare(strict_types=1);

require dirname(__DIR__) . '/src/Database.php';
require dirname(__DIR__) . '/src/Auth.php';
require dirname(__DIR__) . '/src/CaseRepository.php';

Database::migrate();
header('Content-Type: application/json; charset=utf-8');

$method = $_SERVER['REQUEST_METHOD'];
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$rawBody = (string) file_get_contents('php://input');
$body = [];
if ($rawBody !== '') {
    $decoded = json_decode($rawBody);
    if (json_last_error() !== JSON_ERROR_NONE || !is_object($decoded)) {
        http_response_code(400);
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode(['error' => 'body must be a valid JSON object']);
        exit;
    }
    $body = (array) $decoded;
}

function respond(int $code, array $payload): void
{
    http_response_code($code);
    echo json_encode($payload, JSON_UNESCAPED_SLASHES);
    exit;
}

// POST /auth/login
if ($method === 'POST' && $path === '/auth/login') {
    if (!isset($body['username'], $body['password']) || !is_string($body['username']) || !is_string($body['password'])) {
        respond(422, ['error' => 'username and password must be strings']);
    }
    $token = Auth::login((string) ($body['username'] ?? ''), (string) ($body['password'] ?? ''));
    if ($token === null) {
        respond(401, ['error' => 'invalid credentials']);
    }
    respond(200, ['token' => $token]);
}

// everything below requires a valid bearer token
$user = Auth::userFromToken($_SERVER['HTTP_AUTHORIZATION'] ?? null);
if ($user === null) {
    respond(401, ['error' => 'authentication required']);
}

// /cases and /cases/{id}
if ($path === '/cases') {
    if ($method === 'GET') {
        $status = $_GET['status'] ?? null;
        if ($status !== null && (!is_string($status) || !in_array($status, ['open', 'in_progress', 'resolved', 'closed'], true))) {
            respond(422, ['error' => 'invalid status filter']);
        }
        respond(200, ['data' => CaseRepository::all($status)]);
    }
    if ($method === 'POST') {
        try {
            respond(201, ['data' => CaseRepository::create($body, (int) $user['id'])]);
        } catch (InvalidArgumentException $e) {
            respond(422, ['error' => $e->getMessage()]);
        }
    }
}

if (preg_match('#^/cases/(\d+)$#', $path, $m)) {
    $id = (int) $m[1];
    if ($method === 'GET') {
        $case = CaseRepository::find($id);
        $case ? respond(200, ['data' => $case]) : respond(404, ['error' => 'case not found']);
    }
    if ($method === 'PUT') {
        try {
            $case = CaseRepository::update($id, $body);
        } catch (InvalidArgumentException $e) {
            respond(422, ['error' => $e->getMessage()]);
        }
        $case ? respond(200, ['data' => $case]) : respond(404, ['error' => 'case not found']);
    }
    if ($method === 'DELETE') {
        if ($user['role'] !== 'admin') {
            respond(403, ['error' => 'admin role required']);
        }
        CaseRepository::delete($id) ? respond(204, []) : respond(404, ['error' => 'case not found']);
    }
}

respond(404, ['error' => 'route not found']);
