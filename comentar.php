<?php
header('Content-Type: application/json; charset=utf-8');
include 'amizade.php';

$dados = json_decode(file_get_contents('php://input'), true) ?? $_POST;
$usuario = (int) ($dados['usuario_id'] ?? 0);
$postagem = (int) ($dados['postagem_id'] ?? 0);
$texto = trim($dados['texto'] ?? '');

if ($texto == '') {
    http_response_code(400);
    echo json_encode(["erro" => "Escreva o comentário!"]);
    exit;
}

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("SELECT usuario_id FROM postagens WHERE id = ?");
    $comandoSQL->execute([$postagem]);
    $autor = $comandoSQL->fetchColumn();

    if ($autor === false) {
        http_response_code(404);
        echo json_encode(["erro" => "Postagem não encontrada!"]);
        exit;
    }

    if ($autor != $usuario && !saoAmigos($conexao, $usuario, $autor)) {
        http_response_code(403);
        echo json_encode(["erro" => "Só amigos podem comentar nesta postagem!"]);
        exit;
    }

    $comandoSQL = $conexao->prepare("INSERT INTO comentarios (postagem_id, usuario_id, texto) VALUES (?, ?, ?)");
    $comandoSQL->execute([$postagem, $usuario, $texto]);
    http_response_code(201);
    echo json_encode(["sucesso" => "Comentário enviado!"]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao comentar!"]);
}
?>
