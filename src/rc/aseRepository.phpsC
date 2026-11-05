<?php
declare(strict_types=1);

final class CaseRepository
{
    private const STATUSES = ['open', 'in_progress', 'resolved', 'closed'];
    private const PRIORITIES = ['low', 'medium', 'high'];

    public static function all(?string $status): array
    {
        if ($status !== null) {
            $stmt = Database::connection()->prepare('SELECT * FROM cases WHERE status = ? ORDER BY id');
            $stmt->execute([$status]);
        } else {
            $stmt = Database::connection()->query('SELECT * FROM cases ORDER BY id');
        }
        return $stmt->fetchAll();
    }

    public static function find(int $id): ?array
    {
        $stmt = Database::connection()->prepare('SELECT * FROM cases WHERE id = ?');
        $stmt->execute([$id]);
        return $stmt->fetch() ?: null;
    }

    public static function create(array $data, int $userId): array
    {
        self::validate($data, true);
        $stmt = Database::connection()->prepare(
            'INSERT INTO cases (title, description, status, priority, created_by) VALUES (?, ?, ?, ?, ?)'
        );
        $stmt->execute([
            $data['title'],
            $data['description'] ?? '',
            $data['status'] ?? 'open',
            $data['priority'] ?? 'medium',
            $userId,
        ]);
        return self::find((int) Database::connection()->lastInsertId());
    }

    public static function update(int $id, array $data): ?array
    {
        $existing = self::find($id);
        if (!$existing) {
            return null;
        }
        self::validate($data, false);
        $merged = array_merge($existing, array_intersect_key($data, $existing));
        Database::connection()->prepare(
            "UPDATE cases SET title=?, description=?, status=?, priority=?, updated_at=datetime('now') WHERE id=?"
        )->execute([$merged['title'], $merged['description'], $merged['status'], $merged['priority'], $id]);
        return self::find($id);
    }

    public static function delete(int $id): bool
    {
        $stmt = Database::connection()->prepare('DELETE FROM cases WHERE id = ?');
        $stmt->execute([$id]);
        return $stmt->rowCount() > 0;
    }

    private static function validate(array $data, bool $creating): void
    {
        if ($creating && !array_key_exists('title', $data)) {
            throw new InvalidArgumentException('title is required');
        }
        if (array_key_exists('title', $data) && (!is_string($data['title']) || trim($data['title']) === '')) {
            throw new InvalidArgumentException('title must be a non-empty string');
        }
        if (array_key_exists('description', $data) && !is_string($data['description'])) {
            throw new InvalidArgumentException('description must be a string');
        }
        if (isset($data['title']) && mb_strlen($data['title']) > 200) {
            throw new InvalidArgumentException('title must be at most 200 characters');
        }
        if (array_key_exists('status', $data) && !in_array($data['status'], self::STATUSES, true)) {
            throw new InvalidArgumentException('status must be one of: ' . implode(', ', self::STATUSES));
        }
        if (array_key_exists('priority', $data) && !in_array($data['priority'], self::PRIORITIES, true)) {
            throw new InvalidArgumentException('priority must be one of: ' . implode(', ', self::PRIORITIES));
        }
    }
}
