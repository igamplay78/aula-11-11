<?php
header('Content-Type: application/json; charset=utf-8');

$usuario = (int) ($_POST['usuario_id'] ?? 0);
$texto = trim($_POST['texto'] ?? '');
$temFoto = isset($_FILES['foto']) && $_FILES['foto']['error'] == UPLOAD_ERR_OK;
$caminho_final = null;

if ($texto == '') {
    http_response_code(400);
    echo json_encode(["erro" => "Escreva o texto da postagem!"]);
    exit;
}

if ($temFoto) {
    $extensao = strtolower(pathinfo($_FILES['foto']['name'], PATHINFO_EXTENSION));

    if (!in_array($extensao, ['jpg', 'jpeg', 'png', 'gif', 'webp']) || !getimagesize($_FILES['foto']['tmp_name'])) {
        http_response_code(400);
        echo json_encode(["erro" => "A foto precisa ser uma imagem!"]);
        exit;
    }
}

try {
    include 'conexao.php';
    $comandoSQL = $conexao->prepare("SELECT COUNT(*) FROM usuarios WHERE id = ?");
    $comandoSQL->execute([$usuario]);

    if ($comandoSQL->fetchColumn() == 0) {
        http_response_code(403);
        echo json_encode(["erro" => "Faça login para postar!"]);
        exit;
    }

    if ($temFoto) {
        $pasta_destino = "uploads/";
        if (!is_dir($pasta_destino)) {
            mkdir($pasta_destino, 0755, true);
        }
        $caminho_final = $pasta_destino . uniqid() . ".$extensao";

        if (!move_uploaded_file($_FILES['foto']['tmp_name'], $caminho_final)) {
            http_response_code(500);
            echo json_encode(["erro" => "Erro ao receber a foto!"]);
            exit;
        }
    }

    $comandoSQL = $conexao->prepare("INSERT INTO postagens (usuario_id, texto, foto) VALUES (?, ?, ?)");
    $comandoSQL->execute([$usuario, $texto, $caminho_final]);
    http_response_code(201);
    echo json_encode(["sucesso" => "Postagem publicada!"]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao publicar!"]);
}
?>
