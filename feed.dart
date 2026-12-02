import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'amizades.dart';
import 'busca.dart';
import 'main.dart';
import 'postagem.dart';
import 'servidor.dart';

class Feed extends StatefulWidget {
  final Usuario usuario;

  const Feed({super.key, required this.usuario});

  @override
  State<Feed> createState() => _FeedState();
}

class _FeedState extends State<Feed> {
  final TextEditingController textoController = TextEditingController();
  final ImagePicker picker = ImagePicker();
  String? caminhoFoto;
  late Future<List<Postagem>> postagensFuturo;
  String mensagem = '';

  @override
  void initState() {
    super.initState();
    postagensFuturo = buscaPostagens(widget.usuario.id);
  }

  @override
  void dispose() {
    textoController.dispose();
    super.dispose();
  }

  void atualiza() {
    setState(() {
      postagensFuturo = buscaPostagens(widget.usuario.id);
    });
  }

  Future<void> escolheFoto(ImageSource fonte) async {
    final XFile? foto = await picker.pickImage(source: fonte, maxWidth: 1080);
    if (foto != null) {
      setState(() => caminhoFoto = foto.path);
    }
  }

  Future<void> postar() async {
    if (textoController.text.isEmpty) {
      setState(() => mensagem = 'Escreva alguma coisa para postar.');
      return;
    }
    try {
      final resposta =
          await enviaPostagem(widget.usuario.id, textoController.text, caminhoFoto);
      textoController.clear();
      setState(() {
        caminhoFoto = null;
        mensagem = resposta;
      });
      atualiza();
    } catch (e) {
      setState(() => mensagem = textoDoErro(e));
    }
  }

  Future<void> abre(Widget tela) async {
    await Navigator.push(context, MaterialPageRoute(builder: (context) => tela));
    atualiza();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Olá, ${widget.usuario.nome}'),
        actions: [
          TextButton(
            onPressed: () => abre(Busca(usuario: widget.usuario)),
            child: const Text('Buscar'),
          ),
          TextButton(
            onPressed: () => abre(Amizades(usuario: widget.usuario)),
            child: const Text('Amizades'),
          ),
          TextButton(onPressed: () => sair(context), child: const Text('Sair')),
        ],
      ),
      body: ListView(
        children: <Widget>[
          TextField(
            controller: textoController,
            decoration: const InputDecoration(hintText: 'O que está acontecendo?'),
          ),
          Wrap(
            children: [
              ElevatedButton(
                onPressed: () => escolheFoto(ImageSource.camera),
                child: const Text('Câmera'),
              ),
              ElevatedButton(
                onPressed: () => escolheFoto(ImageSource.gallery),
                child: const Text('Galeria'),
              ),
              if (caminhoFoto != null)
                ElevatedButton(
                  onPressed: () => setState(() => caminhoFoto = null),
                  child: const Text('Tirar foto'),
                ),
            ],
          ),
          if (caminhoFoto != null) Image.file(File(caminhoFoto!), height: 150),
          ElevatedButton(onPressed: postar, child: const Text('Postar')),
          Text(mensagem),
          FutureBuilder<List<Postagem>>(
            future: postagensFuturo,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text(textoDoErro(snapshot.error));
              } else if (!snapshot.hasData) {
                return const Text('Carregando postagens...');
              } else if (snapshot.data!.isEmpty) {
                return const Text('Nenhuma postagem ainda.');
              }
              return Column(
                children: [
                  for (var p in snapshot.data!)
                    CartaoPostagem(
                      key: ValueKey(p.id),
                      usuario: widget.usuario,
                      postagem: p,
                      atualiza: atualiza,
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
