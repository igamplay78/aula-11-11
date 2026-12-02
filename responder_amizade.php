<?php
header('Content-Type: application/json; charset=utf-8');

$dados = json_decode(file_get_contents('php://input'), true) ?? $_POST;
$usuario = (int) ($dados['usuario_id'] ?? 0);
$amizade = (int) ($dados['amizade_id'] ?? 0);
$aceitar = (bool) ($dados['aceitar'] ?? false);

try {
    include 'conexao.php';

    if ($aceitar) {
        $comandoSQL = $conexao->prepare("UPDATE amizades SET aceita = 1 WHERE id = ? AND solicitado_id = ? AND aceita = 0");
    } else {
        $comandoSQL = $conexao->prepare("DELETE FROM amizades WHERE id = ? AND solicitado_id = ? AND aceita = 0");
    }
    $comandoSQL->execute([$amizade, $usuario]);

    if ($comandoSQL->rowCount() == 0) {
        http_response_code(404);
        echo json_encode(["erro" => "Pedido não encontrado!"]);
        exit;
    }

    echo json_encode(["sucesso" => $aceitar ? "Amizade aceita!" : "Pedido recusado!"]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao responder o pedido!"]);
}
?>
