<?php
declare(strict_types=1);

final class Auth
{
    public static function login(string $username, string $password): ?string
    {
        $stmt = Database::connection()->prepare('SELECT id, password_hash FROM users WHERE username = ?');
        $stmt->execute([$username]);
        $user = $stmt->fetch();
        if (!$user || !password_verify($password, $user['password_hash'])) {
            return null;
        }
        $token = bin2hex(random_bytes(24));
        Database::connection()->prepare('INSERT INTO tokens (token, user_id) VALUES (?, ?)')
            ->execute([$token, $user['id']]);
        return $token;
    }

    /** @return array{id:int,username:string,role:string}|null */
    public static function userFromToken(?string $header): ?array
    {
        if (!$header || !preg_match('/^Bearer\s+(\S+)$/i', $header, $m)) {
            return null;
        }
        $stmt = Database::connection()->prepare(
            'SELECT u.id, u.username, u.role FROM tokens t JOIN users u ON u.id = t.user_id WHERE t.token = ?'
        );
        $stmt->execute([$m[1]]);
        return $stmt->fetch() ?: null;
    }
}
