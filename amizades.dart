import 'package:flutter/material.dart';

import 'main.dart';
import 'servidor.dart';

class Contato {
  final int id;
  final String nome;

  const Contato({required this.id, required this.nome});

  factory Contato.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'id': int id, 'nome': String nome} => Contato(id: id, nome: nome),
      _ => throw const FormatException('Falha no carregamento...'),
    };
  }
}

class ListaAmizades {
  final List<Contato> pedidos;
  final List<Contato> amigos;

  const ListaAmizades({required this.pedidos, required this.amigos});

  factory ListaAmizades.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'pedidos': List pedidos, 'amigos': List amigos} => ListaAmizades(
          pedidos: pedidos
              .map((c) => Contato.fromJson(c as Map<String, dynamic>))
              .toList(),
          amigos: amigos
              .map((c) => Contato.fromJson(c as Map<String, dynamic>))
              .toList(),
        ),
      _ => throw const FormatException('Falha no carregamento...'),
    };
  }
}

Future<ListaAmizades> buscaAmizades(int eu) async {
  final json = await buscaJson('amizades.php', {'usuario_id': '$eu'});
  return ListaAmizades.fromJson(json as Map<String, dynamic>);
}

Future<String> respondePedido(int eu, int amizade, bool aceitar) async {
  final json = await enviaJson('responder_amizade.php',
      {'usuario_id': eu, 'amizade_id': amizade, 'aceitar': aceitar});
  return '${json['sucesso']}';
}

class Amizades extends StatefulWidget {
  final Usuario usuario;

  const Amizades({super.key, required this.usuario});

  @override
  State<Amizades> createState() => _AmizadesState();
}

class _AmizadesState extends State<Amizades> {
  late Future<ListaAmizades> amizadesFuturo;
  String mensagem = '';

  @override
  void initState() {
    super.initState();
    amizadesFuturo = buscaAmizades(widget.usuario.id);
  }

  Future<void> responde(Contato pedido, bool aceitar) async {
    try {
      final resposta =
          await respondePedido(widget.usuario.id, pedido.id, aceitar);
      setState(() {
        mensagem = resposta;
        amizadesFuturo = buscaAmizades(widget.usuario.id);
      });
    } catch (e) {
      setState(() => mensagem = textoDoErro(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Amizades')),
      body: FutureBuilder<ListaAmizades>(
        future: amizadesFuturo,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text(textoDoErro(snapshot.error));
          } else if (!snapshot.hasData) {
            return const Text('Carregando...');
          }
          final lista = snapshot.data!;
          return ListView(
            children: <Widget>[
              const Text('Pedidos de amizade:'),
              if (lista.pedidos.isEmpty) const Text('Nenhum pedido.'),
              for (var pedido in lista.pedidos)
                Wrap(
                  children: [
                    Text('${pedido.nome} '),
                    ElevatedButton(
                      onPressed: () => responde(pedido, true),
                      child: const Text('Aceitar'),
                    ),
                    ElevatedButton(
                      onPressed: () => responde(pedido, false),
                      child: const Text('Recusar'),
                    ),
                  ],
                ),
              const Divider(),
              const Text('Amigos:'),
              if (lista.amigos.isEmpty) const Text('Nenhum amigo ainda.'),
              for (var amigo in lista.amigos) Text(amigo.nome),
              Text(mensagem),
            ],
          );
        },
      ),
    );
  }
}
