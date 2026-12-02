<?php
header('Content-Type: application/json; charset=utf-8');
include 'amizade.php';

$eu = (int) ($_GET['usuario_id'] ?? 0);
$nome = trim($_GET['nome'] ?? '');

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("SELECT u.id, u.nome, " . situacaoAmizade('u.id') . " AS amizade FROM usuarios u WHERE u.nome LIKE :nome ORDER BY u.nome");
    $comandoSQL->execute(['eu' => $eu, 'nome' => "%$nome%"]);

    $lista = [];
    while ($u = $comandoSQL->fetch(PDO::FETCH_ASSOC)) {
        $lista[] = ["id" => (int) $u['id'], "nome" => $u['nome'], "amizade" => $u['amizade']];
    }

    echo json_encode($lista);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao buscar pessoas!"]);
}
?>
