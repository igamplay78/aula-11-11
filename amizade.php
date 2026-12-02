<?php

function situacaoAmizade($coluna) {
    return "CASE
        WHEN $coluna = :eu THEN 'eu'
        WHEN EXISTS (SELECT 1 FROM amizades a WHERE a.aceita = 1 AND ((a.solicitante_id = :eu AND a.solicitado_id = $coluna) OR (a.solicitante_id = $coluna AND a.solicitado_id = :eu))) THEN 'amigo'
        WHEN EXISTS (SELECT 1 FROM amizades a WHERE a.aceita = 0 AND a.solicitante_id = :eu AND a.solicitado_id = $coluna) THEN 'pedido_enviado'
        WHEN EXISTS (SELECT 1 FROM amizades a WHERE a.aceita = 0 AND a.solicitante_id = $coluna AND a.solicitado_id = :eu) THEN 'pedido_recebido'
        ELSE 'nenhuma'
    END";
}

function saoAmigos($conexao, $eu, $outro) {
    $comandoSQL = $conexao->prepare("SELECT COUNT(*) FROM amizades WHERE aceita = 1 AND ((solicitante_id = ? AND solicitado_id = ?) OR (solicitante_id = ? AND solicitado_id = ?))");
    $comandoSQL->execute([$eu, $outro, $outro, $eu]);
    return $comandoSQL->fetchColumn() > 0;
}

?>
