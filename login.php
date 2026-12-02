<?php
header('Content-Type: application/json; charset=utf-8');

$dados = json_decode(file_get_contents('php://input'), true) ?? $_POST;
$email = trim($dados['email'] ?? '');
$senha = $dados['senha'] ?? '';

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("SELECT id, nome, email, senha FROM usuarios WHERE email = ?");
    $comandoSQL->execute([$email]);
    $usuario = $comandoSQL->fetch(PDO::FETCH_ASSOC);

    if ($usuario && password_verify($senha, $usuario['senha'])) {
        echo json_encode([
            "id" => (int) $usuario['id'],
            "nome" => $usuario['nome'],
            "email" => $usuario['email']
        ]);
    } else {
        http_response_code(401);
        echo json_encode(["erro" => "E-mail ou senha incorretos!"]);
    }
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao entrar!"]);
}
?>
