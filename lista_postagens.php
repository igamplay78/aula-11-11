<?php
header('Content-Type: application/json; charset=utf-8');
include 'amizade.php';

$eu = (int) ($_GET['usuario_id'] ?? 0);
$busca = trim($_GET['busca'] ?? '');

try {
    include 'conexao.php';
    $sql = "SELECT p.id, p.usuario_id AS autor_id, u.nome AS autor, p.texto, p.foto, p.data,
            (SELECT COUNT(*) FROM curtidas c WHERE c.postagem_id = p.id) AS curtidas,
            (SELECT COUNT(*) FROM curtidas c WHERE c.postagem_id = p.id AND c.usuario_id = :eu) AS curti,
            " . situacaoAmizade('p.usuario_id') . " AS amizade
            FROM postagens p JOIN usuarios u ON u.id = p.usuario_id";
    $parametros = ['eu' => $eu];

    $palavras = $busca == '' ? [] : preg_split('/\s+/', $busca);
    foreach ($palavras as $i => $palavra) {
        $sql .= ($i == 0 ? " WHERE " : " AND ") . "p.texto LIKE :palavra$i";
        $parametros["palavra$i"] = "%$palavra%";
    }
    $sql .= " ORDER BY p.id DESC";

    $comandoSQL = $conexao->prepare($sql);
    $comandoSQL->execute($parametros);

    $comentarios = $conexao->prepare("SELECT u.nome AS autor, c.texto FROM comentarios c JOIN usuarios u ON u.id = c.usuario_id WHERE c.postagem_id = ? ORDER BY c.id");

    $lista = [];
    while ($p = $comandoSQL->fetch(PDO::FETCH_ASSOC)) {
        $comentarios->execute([$p['id']]);
        $lista[] = [
            "id" => (int) $p['id'],
            "autor_id" => (int) $p['autor_id'],
            "autor" => $p['autor'],
            "texto" => $p['texto'],
            "foto" => $p['foto'] ?? '',
            "data" => $p['data'],
            "curtidas" => (int) $p['curtidas'],
            "curti" => $p['curti'] > 0,
            "amizade" => $p['amizade'],
            "comentarios" => $comentarios->fetchAll(PDO::FETCH_ASSOC)
        ];
    }

    echo json_encode($lista);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode(["erro" => "Erro ao buscar postagens!"]);
}
?>
