# Em dia

Uma agenda de tarefas com dois clientes, Angular e Flutter, que usam a mesma API em ASP.NET Core. Crie uma tarefa no navegador, marque-a como concluída pelo celular e atualize a lista no navegador para ver o resultado.

<table>
<tr><th>Angular</th><th>Flutter no Android</th></tr>
<tr><td width="73%"><img src="docs/angular.png" alt="Lista de quatro tarefas, com duas concluídas e formulário para adicionar uma tarefa"></td><td><img src="docs/android.png" alt="As mesmas quatro tarefas no emulador Android"></td></tr>
</table>

## Origem e evolução

Releitura do [Todo App 7199](https://github.com/balta-io/7199), de André Baltieri, do balta.io. Implementei a API original em janeiro de 2023 e a modernizei em dezembro de 2026. Os clientes foram reimplementados a partir dos fluxos dos módulos oficiais, com uma nova interface e o contrato em português da minha API.

| Módulo do curso | Implementação neste projeto |
| --- | --- |
| [7196 · API](https://github.com/balta-io/7196) | [ASP.NET Core 10 e EF Core](api) com SQLite, comandos e consultas separados, validação e repositório por usuário |
| [7197 · Web](https://github.com/balta-io/7197) | [Angular 21](web) com componentes standalone, signals, HttpClient e Vitest |
| [7198 · Mobile](https://github.com/balta-io/7198) | [Flutter e Dart](mobile) com Material, repositório HTTP e testes de widgets |

A migração corrigiu dois problemas da primeira versão. Editar um título criava outra tarefa. Reabrir uma tarefa a marcava como concluída novamente. Os [testes do handler](api/Todo.Domain.Tests/HandlerTests/AlterarTarefaTests.cs) cobrem os dois casos e a tentativa de editar uma tarefa de outro usuário.

## Executar a demonstração

Ambiente usado nos testes em Linux com .NET SDK 10, Node.js 24, npm 11, Flutter 3.50.4, Dart 3.14.4, Bash e Python 3. Na raiz do repositório, execute

```bash
./demo.sh
```

O script restaura as dependências, compila os projetos e inicia os serviços. Use Ctrl+C para encerrar.

- [Angular](http://127.0.0.1:4297)
- [Flutter Web](http://127.0.0.1:8098)
- [Estado da API](http://127.0.0.1:5196/health)

O perfil local usa uma conta compartilhada, aceita conexões de loopback e grava em `api/Todo.Domain.Api/todo.db`. A primeira execução começa com a lista vazia. Os filtros **Hoje**, **Amanhã** e **Todas** incluem as tarefas concluídas. Use o botão de atualizar para buscar mudanças feitas em outro dispositivo.

### Android

Com a API em execução e um emulador aberto, execute na pasta `mobile`

```bash
flutter pub get
flutter devices
flutter run -d ID_DO_EMULADOR
```

O endereço padrão no emulador é `http://10.0.2.2:5196`. O comando `flutter build apk --debug` gera o arquivo `build/app/outputs/flutter-apk/app-debug.apk`. Para um aparelho conectado por USB, consulte o [guia mobile](mobile/README.md).

### Desenvolvimento

Abra um terminal para cada módulo e execute a partir da raiz.

| Serviço | Comando |
| --- | --- |
| API | `dotnet run --project api/Todo.Domain.Api` |
| Angular | `cd web && npm ci && npm start` |
| Flutter Web | `cd mobile && flutter run -d chrome --web-port 8098` |

## Contrato HTTP

As rotas usam o prefixo `/v1/todos`. A API atribui o usuário a partir da sessão. A data representa o dia escolhido, sem conversão de fuso.

| Método | Caminho relativo | Corpo ou resultado |
| --- | --- | --- |
| GET | raiz | Todas as tarefas do usuário |
| GET | `/concluidas` ou `/nao-concluidas` | Filtra pelo estado. Acrescente `/hoje` ou `/amanha` para usar o calendário do servidor |
| POST | raiz | `{"titulo":"Revisar a API","data":"2026-12-26"}` |
| PUT | raiz | `{"id":"<uuid>","titulo":"Revisar os testes"}` |
| PUT | `/marcar-como-concluida` ou `/marcar-como-nao-concluida` | `{"id":"<uuid>"}` |

## Testes

Execute `./verificar.sh` para compilar a solução e rodar os testes de domínio, componente Angular, widget Flutter e comunicação HTTP. O script também executa a análise estática do Flutter e gera os dois builds web.

## Autenticação opcional

O login com Google via Firebase é opcional no desenvolvimento. Fora do ambiente de desenvolvimento, a API exige o identificador do projeto. A demonstração local não deve ser exposta na rede.

1. Habilite o provedor Google no Firebase Authentication e registre os aplicativos. Autorize o domínio de desenvolvimento usado no navegador.
2. Inicie a API com `Firebase__ProjectId=seu-projeto dotnet run --project api/Todo.Domain.Api`. A API valida o token do Firebase e usa o identificador do usuário nas consultas.
3. No Angular, salve a configuração pública do app web do Firebase em `web/public/firebase.json`, em formato JSON, e inicie com `npm start` na pasta `web`.
4. No Flutter, use `--dart-define-from-file=firebase.local.json` com as chaves `FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_APP_ID` e `FIREBASE_SENDER_ID` do app da plataforma. No Android, registre a assinatura de depuração e inclua `GOOGLE_SERVER_CLIENT_ID` com o ID OAuth do cliente web.

Os dois arquivos locais de configuração ficam fora do Git. Nunca inclua uma chave de conta de serviço nos clientes.

A validação local cobriu Android, Angular, Flutter Web e a rejeição de requisições sem token no modo Firebase. O login com uma conta real e a compilação iOS permanecem sem validação.
