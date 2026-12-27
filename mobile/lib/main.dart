import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'todo_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = TodoRepository(http.Client());
  await repo.iniciar();
  runApp(Agenda(repo: repo));
}

const verde = Color(0xff116b58);
const escuro = Color(0xff103e37);

class Agenda extends StatelessWidget {
  final TodoRepository repo;
  const Agenda({super.key, required this.repo});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Em dia',
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: verde, primary: verde),
      scaffoldBackgroundColor: const Color(0xfff6f7f3),
    ),
    home: Pagina(repo: repo),
  );
}

class Pagina extends StatefulWidget {
  const Pagina({super.key, required this.repo});
  final TodoRepository repo;
  @override
  State<Pagina> createState() => _PaginaState();
}

class _PaginaState extends State<Pagina> {
  List<Tarefa> tarefas = [];
  int indice = 0;
  bool ocupado = false;
  String? erro;
  TodoRepository get repo => widget.repo;
  DateTime get data {
    final d = DateTime.now();
    return DateTime(d.year, d.month, d.day + (indice == 1 ? 1 : 0));
  }

  @override
  void initState() {
    super.initState();
    atualizar();
  }

  Future<void> atualizar([Future<void> Function()? acao]) async {
    if (ocupado) return;
    setState(() {
      ocupado = true;
      erro = null;
    });
    try {
      await acao?.call();
      tarefas = repo.conectado ? await repo.listar() : [];
    } catch (_) {
      erro = 'Falha ao sincronizar. Confira a conexão.';
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<void> editar([Tarefa? tarefa]) async {
    final valor = await showDialog<({String titulo, DateTime data})>(
      context: context,
      builder: (_) => Editor(tarefa: tarefa, data: tarefa?.data ?? data),
    );
    if (valor == null || !mounted) return;
    await atualizar(() async {
      await repo.salvar(valor.titulo, valor.data, tarefa);
      if (indice != 2 && dia(valor.data) != dia(data)) indice = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lista =
        tarefas.where((t) => indice == 2 || dia(t.data) == dia(data)).toList()
          ..sort(
            (a, b) => a.concluido == b.concluido
                ? a.data.compareTo(b.data)
                : a.concluido
                ? 1
                : -1,
          );
    final feitas = lista.where((t) => t.concluido).length;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: const Icon(Icons.checklist_rounded, color: verde, size: 30),
        titleSpacing: 0,
        title: const Text(
          'Em dia',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (repo.demo) const Text('Demo local'),
          if (repo.conectado)
            IconButton(
              tooltip: 'Atualizar',
              onPressed: ocupado ? null : () => atualizar(),
              icon: const Icon(Icons.refresh),
            ),
          if (!repo.demo && repo.conectado)
            IconButton(
              tooltip: 'Sair',
              onPressed: ocupado ? null : () => atualizar(repo.sair),
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      floatingActionButton: repo.conectado
          ? FloatingActionButton.extended(
              foregroundColor: Colors.white,
              backgroundColor: verde,
              onPressed: ocupado ? null : () => editar(),
              icon: const Icon(Icons.add),
              label: const Text('Nova tarefa'),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (ocupado) const LinearProgressIndicator(),
                if (erro != null)
                  TextButton(
                    onPressed: () => atualizar(),
                    child: Text('$erro Tentar novamente'),
                  ),
                if (!repo.conectado)
                  Center(
                    child: FilledButton(
                      onPressed: ocupado ? null : () => atualizar(repo.entrar),
                      child: const Text('Entrar com Google'),
                    ),
                  )
                else ...[
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: escuro,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Minhas tarefas',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.wb_sunny_rounded,
                              color: Color(0xffffd582),
                              size: 32,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          '$feitas de ${lista.length} concluídas',
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: lista.isEmpty ? 0 : feitas / lista.length,
                          color: const Color(0xffffd582),
                          backgroundColor: Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                          minHeight: 6,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 0, label: Text('Hoje')),
                        ButtonSegment(value: 1, label: Text('Amanhã')),
                        ButtonSegment(value: 2, label: Text('Todas')),
                      ],
                      selected: {indice},
                      onSelectionChanged: ocupado
                          ? null
                          : (s) {
                              setState(() => indice = s.first);
                              atualizar();
                            },
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => atualizar(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 96),
                        children: [
                          if (lista.isEmpty && !ocupado && erro == null)
                            const Padding(
                              padding: EdgeInsets.only(top: 50),
                              child: Center(
                                child: Text('Nenhuma tarefa neste período.'),
                              ),
                            ),
                          for (final t in lista)
                            Card(
                              color: Colors.white,
                              elevation: 0,
                              child: ListTile(
                                leading: Checkbox(
                                  shape: const CircleBorder(),
                                  value: t.concluido,
                                  semanticLabel: t.concluido
                                      ? 'Reabrir'
                                      : 'Concluir',
                                  onChanged: ocupado
                                      ? null
                                      : (_) =>
                                            atualizar(() => repo.alternar(t)),
                                ),
                                title: Text(
                                  t.titulo,
                                  style: TextStyle(
                                    decoration: t.concluido
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                subtitle: Text(
                                  dia(t.data).split('-').reversed.join('/'),
                                ),
                                trailing: IconButton(
                                  tooltip: 'Editar',
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: ocupado ? null : () => editar(t),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Editor extends StatefulWidget {
  final Tarefa? tarefa;
  final DateTime data;
  const Editor({super.key, this.tarefa, required this.data});
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  late DateTime data = widget.data;
  late String titulo = widget.tarefa?.titulo ?? '';
  void salvar() {
    if (titulo.trim().length >= 3) {
      Navigator.pop(context, (titulo: titulo.trim(), data: data));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.tarefa == null ? 'Nova tarefa' : 'Editar tarefa'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: titulo,
            autofocus: true,
            maxLength: 160,
            decoration: const InputDecoration(
              labelText: 'Título',
              helperText: 'Mínimo de 3 caracteres',
            ),
            onChanged: (v) => setState(() => titulo = v),
            onFieldSubmitted: (_) => salvar(),
          ),
          if (widget.tarefa == null)
            TextButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: Text(dia(data).split('-').reversed.join('/')),
              onPressed: () async {
                final escolha = await showDatePicker(
                  context: context,
                  initialDate: data,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(9999, 12, 31),
                );
                if (mounted && escolha != null) setState(() => data = escolha);
              },
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: titulo.trim().length >= 3 ? salvar : null,
        child: const Text('Salvar'),
      ),
    ],
  );
}
