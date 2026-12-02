import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'feed.dart';
import 'servidor.dart';

Future<Usuario> cadastroUsuario(String nome, String email, String senha) async {
  final json = await enviaJson('salva_usuario.php', {
    'nome': nome,
    'email': email,
    'senha': senha,
  });
  return Usuario.fromJson(json);
}

Future<Usuario> loginUsuario(String email, String senha) async {
  final json = await enviaJson('login.php', {'email': email, 'senha': senha});
  final usuario = Usuario.fromJson(json);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('id', usuario.id);
  await prefs.setString('nome', usuario.nome);
  await prefs.setString('email', usuario.email);
  return usuario;
}

Future<Usuario?> usuarioSalvo() async {
  final prefs = await SharedPreferences.getInstance();
  final id = prefs.getInt('id');
  final nome = prefs.getString('nome');
  final email = prefs.getString('email');
  if (id == null || nome == null || email == null) return null;
  return Usuario(id: id, nome: nome, email: email);
}

Future<void> sair(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => const Inicio()),
    (rota) => false,
  );
}

void abreFeed(BuildContext context, Usuario usuario) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => Feed(usuario: usuario)),
  );
}

class Usuario {
  final int id;
  final String nome;
  final String email;

  const Usuario({required this.id, required this.nome, required this.email});

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'id': int id, 'nome': String nome, 'email': String email} =>
        Usuario(id: id, nome: nome, email: email),
      _ => throw const FormatException('Falha no carregamento...'),
    };
  }
}

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Twt',
      home: Inicio(),
    );
  }
}

class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  final TextEditingController nomeController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();
  Future<Usuario>? usuarioFuturo;
  String mensagem = '';

  @override
  void initState() {
    super.initState();
    usuarioSalvo().then((usuario) {
      if (usuario != null && mounted) {
        abreFeed(context, usuario);
      }
    });
  }

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login ou cadastro')),
      body: ListView(
        children: <Widget>[
          TextField(
            controller: nomeController,
            decoration: const InputDecoration(hintText: 'Nome (só no cadastro)'),
          ),
          TextField(
            controller: emailController,
            decoration: const InputDecoration(hintText: 'Email'),
          ),
          TextField(
            controller: senhaController,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'Senha'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (emailController.text.isEmpty || senhaController.text.isEmpty) {
                setState(() => mensagem = 'Digite o email e a senha.');
                return;
              }
              try {
                final usuario =
                    await loginUsuario(emailController.text, senhaController.text);
                if (!context.mounted) return;
                abreFeed(context, usuario);
              } catch (e) {
                setState(() => mensagem = textoDoErro(e));
              }
            },
            child: const Text('Entrar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nomeController.text.isEmpty ||
                  emailController.text.isEmpty ||
                  senhaController.text.isEmpty) {
                setState(() => mensagem = 'Preencha nome, email e senha.');
                return;
              }
              setState(() {
                mensagem = '';
                usuarioFuturo = cadastroUsuario(nomeController.text,
                    emailController.text, senhaController.text);
              });
            },
            child: const Text('Cadastrar'),
          ),
          Text(mensagem),
          if (usuarioFuturo != null)
            FutureBuilder<Usuario>(
              future: usuarioFuturo,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(
                      'Usuário ${snapshot.data!.nome} cadastrado! Agora é só entrar.');
                } else if (snapshot.hasError) {
                  return Text(textoDoErro(snapshot.error));
                }
                return const Text('Cadastrando...');
              },
            ),
        ],
      ),
    );
  }
}
