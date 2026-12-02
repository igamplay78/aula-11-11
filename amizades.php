<?php
header('Content-Type: application/json; charset=utf-8');

$eu = (int) ($_GET['usuario_id'] ?? 0);

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("SELECT a.id, u.nome FROM amizades a JOIN usuarios u ON u.id = a.solicitante_id WHERE a.solicitado_id = ? AND a.aceita = 0 ORDER BY a.id");
    $comandoSQL->execute([$eu]);
    $pedidos = [];
    while ($p = $comandoSQL->fetch(PDO::FETCH_ASSOC)) {
        $pedidos[] = ["id" => (int) $p['id'], "nome" => $p['nome']];
    }

    $comandoSQL = $conexao->prepare("SELECT u.id, u.nome FROM amizades a JOIN usuarios u ON u.id = IF(a.solicitante_id = :eu, a.solicitado_id, a.solicitante_id) WHERE a.aceita = 1 AND (a.solicitante_id = :eu OR a.solicitado_id = :eu) ORDER BY u.nome");
    $comandoSQL->execute(['eu' => $eu]);
    $amigos = [];
    while ($a = $comandoSQL->fetch(PDO::FETCH_ASSOC)) {
        $amigos[] = ["id" => (int) $a['id'], "nome" => $a['nome']];
    }

    echo json_encode(["pedidos" => $pedidos, "amigos" => $amigos]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao buscar amizades!"]);
}
?>
