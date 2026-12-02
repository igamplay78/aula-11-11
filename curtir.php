<?php
header('Content-Type: application/json; charset=utf-8');

$dados = json_decode(file_get_contents('php://input'), true) ?? $_POST;
$usuario = (int) ($dados['usuario_id'] ?? 0);
$postagem = (int) ($dados['postagem_id'] ?? 0);

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("DELETE FROM curtidas WHERE usuario_id = ? AND postagem_id = ?");
    $comandoSQL->execute([$usuario, $postagem]);

    if ($comandoSQL->rowCount() > 0) {
        echo json_encode(["sucesso" => "Curtida removida!", "curti" => false]);
    } else {
        $comandoSQL = $conexao->prepare("INSERT INTO curtidas (usuario_id, postagem_id) VALUES (?, ?)");
        $comandoSQL->execute([$usuario, $postagem]);
        echo json_encode(["sucesso" => "Postagem curtida!", "curti" => true]);
    }
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao curtir!"]);
}
?>
