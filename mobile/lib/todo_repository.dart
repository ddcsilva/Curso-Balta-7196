import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

String dia(DateTime data) => data.toIso8601String().substring(0, 10);

class Tarefa {
  final String id;
  final String titulo;
  final DateTime data;
  final bool concluido;
  Tarefa(Map<String, dynamic> json)
    : id = json['id'],
      titulo = json['titulo'],
      data = DateTime.parse(json['data']),
      concluido = json['concluido'];
}

class TodoRepository {
  static const projeto = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _url = String.fromEnvironment('API_URL');
  final http.Client client;
  TodoRepository(this.client);

  String get base => _url.isNotEmpty
      ? _url
      : !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:5196'
      : 'http://127.0.0.1:5196';
  bool get demo => projeto.isEmpty;
  bool get conectado => demo || FirebaseAuth.instance.currentUser != null;

  Future<void> iniciar() async {
    if (demo) return;
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        projectId: projeto,
        apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
        authDomain: '$projeto.firebaseapp.com',
        appId: String.fromEnvironment('FIREBASE_APP_ID'),
        messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
      ),
    );
    if (!kIsWeb) {
      await GoogleSignIn.instance.initialize(
        serverClientId: const String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID'),
      );
    }
  }

  Future<void> entrar() async {
    if (kIsWeb) {
      await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
    } else {
      final conta = await GoogleSignIn.instance.authenticate();
      await FirebaseAuth.instance.signInWithCredential(
        GoogleAuthProvider.credential(idToken: conta.authentication.idToken),
      );
    }
  }

  Future<void> sair() async {
    await FirebaseAuth.instance.signOut();
    if (!kIsWeb) await GoogleSignIn.instance.signOut();
  }

  Future<Object?> _enviar(
    String metodo,
    String caminho, [
    Map<String, String>? corpo,
  ]) async {
    final request = http.Request(metodo, Uri.parse('$base/v1/todos$caminho'));
    if (!demo) {
      request.headers['Authorization'] =
          'Bearer ${await FirebaseAuth.instance.currentUser!.getIdToken()}';
    }
    if (corpo != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(corpo);
    }
    final resposta = await http.Response.fromStream(
      await client.send(request).timeout(const Duration(seconds: 10)),
    );
    if (resposta.statusCode >= 300) {
      throw http.ClientException('HTTP ${resposta.statusCode}');
    }
    return jsonDecode(utf8.decode(resposta.bodyBytes));
  }

  Future<List<Tarefa>> listar() async {
    final dados = await _enviar('GET', '') as List;
    return dados.map((item) => Tarefa(item)).toList();
  }

  Future<void> salvar(String titulo, DateTime data, Tarefa? anterior) async {
    if (anterior == null) {
      await _enviar('POST', '', {'titulo': titulo, 'data': dia(data)});
    } else {
      await _enviar('PUT', '', {'titulo': titulo, 'id': anterior.id});
    }
  }

  Future<void> alternar(Tarefa item) async {
    await _enviar(
      'PUT',
      item.concluido ? '/marcar-como-nao-concluida' : '/marcar-como-concluida',
      {'id': item.id},
    );
  }
}
