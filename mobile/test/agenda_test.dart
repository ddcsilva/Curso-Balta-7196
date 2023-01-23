import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_balta/main.dart';
import 'package:todo_balta/todo_repository.dart';

void main() {
  testWidgets('Mostra a tarefa de hoje, conclui e reabre', (tester) async {
    bool concluida = false;
    final repo = TodoRepository(
      MockClient((request) async {
        if (request.method == 'PUT') {
          expect(jsonDecode(request.body)['id'], '42');
          concluida = request.url.path.endsWith('/marcar-como-concluida');
          return Response('{}', 200);
        }
        return Response(
          jsonEncode([
            {
              'id': '42',
              'titulo': 'Estudar Flutter',
              'data': dia(DateTime.now()),
              'concluido': concluida,
            },
          ]),
          200,
        );
      }),
    );
    await tester.pumpWidget(Agenda(repo: repo));
    await tester.pumpAndSettle();
    expect(find.text('Estudar Flutter'), findsOneWidget);
    for (final esperado in [true, false]) {
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, esperado);
    }
  });
  test('Cria com a data local e preserva acentos', () async {
    final repo = TodoRepository(
      MockClient((r) async {
        expect(r.method, 'POST');
        expect(jsonDecode(r.body), {
          'titulo': 'Integração',
          'data': '2026-12-26',
        });
        return Response('{}', 200);
      }),
    );
    await repo.salvar('Integração', DateTime(2026, 12, 26, 23), null);
  });
}
