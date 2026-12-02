import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'main.dart';
import 'servidor.dart';

class Comentario {
  final String autor;
  final String texto;

  const Comentario({required this.autor, required this.texto});

  factory Comentario.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'autor': String autor, 'texto': String texto} =>
        Comentario(autor: autor, texto: texto),
      _ => throw const FormatException('Falha no carregamento...'),
    };
  }
}

class Postagem {
  final int id;
  final int autorId;
  final String autor;
  final String texto;
  final String foto;
  final String data;
  final int curtidas;
  final bool curti;
  final String amizade;
  final List<Comentario> comentarios;

  const Postagem(
      {required this.id,
      required this.autorId,
      required this.autor,
      required this.texto,
      required this.foto,
      required this.data,
      required this.curtidas,
      required this.curti,
      required this.amizade,
      required this.comentarios});

  factory Postagem.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {
        'id': int id,
        'autor_id': int autorId,
        'autor': String autor,
        'texto': String texto,
        'foto': String foto,
        'data': String data,
        'curtidas': int curtidas,
        'curti': bool curti,
        'amizade': String amizade,
        'comentarios': List comentarios
      } =>
        Postagem(
          id: id,
          autorId: autorId,
          autor: autor,
          texto: texto,
          foto: foto,
          data: data,
          curtidas: curtidas,
          curti: curti,
          amizade: amizade,
          comentarios: comentarios
              .map((c) => Comentario.fromJson(c as Map<String, dynamic>))
              .toList(),
        ),
      _ => throw const FormatException('Falha no carregamento...'),
    };
  }
}

Future<List<Postagem>> buscaPostagens(int eu, [String busca = '']) async {
  final lista = await buscaJson(
      'lista_postagens.php', {'usuario_id': '$eu', 'busca': busca}) as List;
  return lista
      .map((p) => Postagem.fromJson(p as Map<String, dynamic>))
      .toList();
}

Future<String> enviaPostagem(int eu, String texto, String? caminhoFoto) async {
  final request =
      http.MultipartRequest('POST', Uri.parse('$servidor/salva_postagem.php'));
  request.fields['usuario_id'] = '$eu';
  request.fields['texto'] = texto;
  if (caminhoFoto != null) {
    request.files.add(await http.MultipartFile.fromPath('foto', caminhoFoto));
  }

  final resposta = await http.Response.fromStream(await request.send());
  if (resposta.statusCode == 200 || resposta.statusCode == 201) {
    return '${jsonDecode(resposta.body)['sucesso']}';
  } else {
    throw Exception(erroDe(resposta));
  }
}

Future<String> curtir(int eu, int postagem) async {
  final json = await enviaJson(
      'curtir.php', {'usuario_id': eu, 'postagem_id': postagem});
  return '${json['sucesso']}';
}

Future<String> comentar(int eu, int postagem, String texto) async {
  final json = await enviaJson('comentar.php',
      {'usuario_id': eu, 'postagem_id': postagem, 'texto': texto});
  return '${json['sucesso']}';
}

Future<String> pedirAmizade(int eu, int amigo) async {
  final json =
      await enviaJson('pedir_amizade.php', {'usuario_id': eu, 'amigo_id': amigo});
  return '${json['sucesso']}';
}

class CartaoPostagem extends StatefulWidget {
  final Usuario usuario;
  final Postagem postagem;
  final VoidCallback atualiza;

  const CartaoPostagem(
      {super.key,
      required this.usuario,
      required this.postagem,
      required this.atualiza});

  @override
  State<CartaoPostagem> createState() => _CartaoPostagemState();
}

class _CartaoPostagemState extends State<CartaoPostagem> {
  final TextEditingController comentarioController = TextEditingController();
  String mensagem = '';

  @override
  void dispose() {
    comentarioController.dispose();
    super.dispose();
  }

  Future<void> executa(Future<String> Function() tarefa) async {
    try {
      final resposta = await tarefa();
      setState(() => mensagem = resposta);
      widget.atualiza();
    } catch (e) {
      setState(() => mensagem = textoDoErro(e));
    }
  }

  Widget amizade(Postagem p) {
    if (p.amizade == 'nenhuma') {
      return ElevatedButton(
        onPressed: () => executa(() => pedirAmizade(widget.usuario.id, p.autorId)),
        child: const Text('Pedir amizade'),
      );
    } else if (p.amizade == 'pedido_enviado') {
      return const Text('Amizade pedida');
    } else if (p.amizade == 'pedido_recebido') {
      return const Text('Te pediu amizade');
    } else if (p.amizade == 'amigo') {
      return const Text('Amigo');
    }
    return const Text('Sua postagem');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.postagem;
    final podeComentar = p.amizade == 'eu' || p.amizade == 'amigo';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${p.autor} - ${p.data}'),
        Text(p.texto),
        if (p.foto != '') Image.network('$servidor/${p.foto}', height: 200),
        Wrap(
          children: [
            ElevatedButton(
              onPressed: () => executa(() => curtir(widget.usuario.id, p.id)),
              child: Text(p.curti ? 'Descurtir' : 'Curtir'),
            ),
            Text(' ${p.curtidas} curtidas  '),
            amizade(p),
          ],
        ),
        for (var c in p.comentarios) Text('${c.autor}: ${c.texto}'),
        if (podeComentar)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: comentarioController,
                  decoration: const InputDecoration(hintText: 'Comentário'),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (comentarioController.text.isEmpty) return;
                  final texto = comentarioController.text;
                  comentarioController.clear();
                  executa(() => comentar(widget.usuario.id, p.id, texto));
                },
                child: const Text('Comentar'),
              ),
            ],
          )
        else
          const Text('Só amigos podem comentar.'),
        if (mensagem != '') Text(mensagem),
        const Divider(),
      ],
    );
  }
}
