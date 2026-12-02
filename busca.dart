import 'package:flutter/material.dart';

import 'main.dart';
import 'postagem.dart';
import 'servidor.dart';

class Pessoa {
  final int id;
  final String nome;
  final String amizade;

  const Pessoa({required this.id, required this.nome, required this.amizade});

  factory Pessoa.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'id': int id, 'nome': String nome, 'amizade': String amizade} =>
        Pessoa(id: id, nome: nome, amizade: amizade),
      _ => throw const FormatException('Falha no carregamento...'),
    };
  }
}

Future<List<Pessoa>> buscaPessoas(int eu, String nome) async {
  final lista = await buscaJson(
      'busca_usuarios.php', {'usuario_id': '$eu', 'nome': nome}) as List;
  return lista.map((p) => Pessoa.fromJson(p as Map<String, dynamic>)).toList();
}

class Busca extends StatefulWidget {
  final Usuario usuario;

  const Busca({super.key, required this.usuario});

  @override
  State<Busca> createState() => _BuscaState();
}

class _BuscaState extends State<Busca> {
  final TextEditingController pessoaController = TextEditingController();
  final TextEditingController palavrasController = TextEditingController();
  Future<List<Pessoa>>? pessoasFuturo;
  Future<List<Postagem>>? postagensFuturo;
  String nomeBuscado = '';
  String palavrasBuscadas = '';
  String mensagem = '';

  @override
  void dispose() {
    pessoaController.dispose();
    palavrasController.dispose();
    super.dispose();
  }

  void buscaPessoa() {
    setState(() {
      nomeBuscado = pessoaController.text;
      pessoasFuturo = buscaPessoas(widget.usuario.id, nomeBuscado);
    });
  }

  void buscaPostagem() {
    setState(() {
      palavrasBuscadas = palavrasController.text;
      postagensFuturo = buscaPostagens(widget.usuario.id, palavrasBuscadas);
    });
  }

  Widget situacao(Pessoa pessoa) {
    if (pessoa.amizade == 'nenhuma') {
      return ElevatedButton(
        onPressed: () async {
          try {
            final resposta = await pedirAmizade(widget.usuario.id, pessoa.id);
            setState(() => mensagem = resposta);
            buscaPessoa();
          } catch (e) {
            setState(() => mensagem = textoDoErro(e));
          }
        },
        child: const Text('Pedir amizade'),
      );
    } else if (pessoa.amizade == 'pedido_enviado') {
      return const Text(' - amizade pedida');
    } else if (pessoa.amizade == 'pedido_recebido') {
      return const Text(' - te pediu amizade');
    } else if (pessoa.amizade == 'amigo') {
      return const Text(' - amigo');
    }
    return const Text(' - você');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Busca')),
      body: ListView(
        children: <Widget>[
          TextField(
            controller: pessoaController,
            decoration: const InputDecoration(hintText: 'Nome da pessoa'),
          ),
          ElevatedButton(onPressed: buscaPessoa, child: const Text('Buscar pessoa')),
          if (pessoasFuturo != null)
            FutureBuilder<List<Pessoa>>(
              future: pessoasFuturo,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(textoDoErro(snapshot.error));
                } else if (!snapshot.hasData) {
                  return const Text('Buscando...');
                } else if (snapshot.data!.isEmpty) {
                  return const Text('Ninguém encontrado.');
                }
                return Column(
                  children: [
                    for (var pessoa in snapshot.data!)
                      Wrap(children: [Text(pessoa.nome), situacao(pessoa)]),
                  ],
                );
              },
            ),
          Text(mensagem),
          const Divider(),
          TextField(
            controller: palavrasController,
            decoration: const InputDecoration(hintText: 'Palavras da postagem'),
          ),
          ElevatedButton(
              onPressed: buscaPostagem, child: const Text('Buscar postagem')),
          if (postagensFuturo != null)
            FutureBuilder<List<Postagem>>(
              future: postagensFuturo,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(textoDoErro(snapshot.error));
                } else if (!snapshot.hasData) {
                  return const Text('Buscando...');
                } else if (snapshot.data!.isEmpty) {
                  return const Text('Nenhuma postagem encontrada.');
                }
                return Column(
                  children: [
                    for (var p in snapshot.data!)
                      CartaoPostagem(
                        key: ValueKey(p.id),
                        usuario: widget.usuario,
                        postagem: p,
                        atualiza: () => setState(() {
                          postagensFuturo = buscaPostagens(
                              widget.usuario.id, palavrasBuscadas);
                        }),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
