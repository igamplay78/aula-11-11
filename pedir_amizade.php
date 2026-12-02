<?php
header('Content-Type: application/json; charset=utf-8');

$dados = json_decode(file_get_contents('php://input'), true) ?? $_POST;
$usuario = (int) ($dados['usuario_id'] ?? 0);
$amigo = (int) ($dados['amigo_id'] ?? 0);

if ($usuario == $amigo) {
    http_response_code(400);
    echo json_encode(["erro" => "Você não pode pedir amizade para você mesmo!"]);
    exit;
}

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("SELECT COUNT(*) FROM amizades WHERE (solicitante_id = ? AND solicitado_id = ?) OR (solicitante_id = ? AND solicitado_id = ?)");
    $comandoSQL->execute([$usuario, $amigo, $amigo, $usuario]);

    if ($comandoSQL->fetchColumn() > 0) {
        http_response_code(409);
        echo json_encode(["erro" => "Já existe um pedido ou amizade com essa pessoa!"]);
        exit;
    }

    $comandoSQL = $conexao->prepare("INSERT INTO amizades (solicitante_id, solicitado_id) VALUES (?, ?)");
    $comandoSQL->execute([$usuario, $amigo]);
    http_response_code(201);
    echo json_encode(["sucesso" => "Pedido de amizade enviado!"]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao pedir amizade!"]);
}
?>
