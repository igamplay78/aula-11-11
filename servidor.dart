import 'dart:convert';

import 'package:http/http.dart' as http;

const servidor = 'http://10.106.76.18:8080';

const cabecalho = <String, String>{
  'Content-Type': 'application/json; charset=UTF-8'
};

String erroDe(http.Response resposta) {
  try {
    return '${jsonDecode(resposta.body)['erro']}';
  } catch (e) {
    return 'Falha ao falar com o servidor.';
  }
}

String textoDoErro(Object? erro) {
  return '$erro'.replaceFirst('Exception: ', '');
}

Future<Map<String, dynamic>> enviaJson(
    String arquivo, Map<String, dynamic> dados) async {
  final resposta = await http.post(
    Uri.parse('$servidor/$arquivo'),
    body: jsonEncode(dados),
    headers: cabecalho,
  );

  if (resposta.statusCode == 200 || resposta.statusCode == 201) {
    return jsonDecode(resposta.body) as Map<String, dynamic>;
  } else {
    throw Exception(erroDe(resposta));
  }
}

Future<dynamic> buscaJson(String arquivo, Map<String, String> parametros) async {
  final resposta = await http.get(
    Uri.parse('$servidor/$arquivo').replace(queryParameters: parametros),
  );

  if (resposta.statusCode == 200) {
    return jsonDecode(resposta.body);
  } else {
    throw Exception(erroDe(resposta));
  }
}
