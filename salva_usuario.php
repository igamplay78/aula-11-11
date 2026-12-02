<?php
header('Content-Type: application/json; charset=utf-8');

$dados = json_decode(file_get_contents('php://input'), true) ?? $_POST;
$nome = trim($dados['nome'] ?? '');
$email = trim($dados['email'] ?? '');
$senha = $dados['senha'] ?? '';

if ($nome == '' || $email == '' || $senha == '') {
    http_response_code(400);
    echo json_encode(["erro" => "Preencha os dados!"]);
    exit;
}

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("INSERT INTO usuarios (nome, email, senha) VALUES (?, ?, ?)");
    $comandoSQL->execute([$nome, $email, password_hash($senha, PASSWORD_DEFAULT)]);
    http_response_code(201);
    echo json_encode([
        "id" => (int) $conexao->lastInsertId(),
        "nome" => $nome,
        "email" => $email
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro no cadastro! Esse e-mail já pode estar em uso."]);
}
?>
