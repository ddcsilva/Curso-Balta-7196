# Em dia

[![Testes e builds da main](https://github.com/ddcsilva/Curso-Balta-7196/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/ddcsilva/Curso-Balta-7196/actions/workflows/ci.yml)

Projeto de portfólio desenvolvido a partir dos cursos **Todo App**, de André Baltieri no balta.io. O [projeto oficial 7199](https://github.com/balta-io/7199) reúne os três cursos de API, web e mobile.

O Em dia é uma agenda de tarefas com dois clientes, Angular e Flutter, que compartilham uma API em ASP.NET Core. Para experimentar, crie uma tarefa no navegador, marque-a como concluída no celular e clique em **Atualizar** no navegador.

<table>
<tr><th>Angular</th><th>Flutter no Android</th></tr>
<tr><td width="73%"><img src="docs/angular.png" alt="Lista de quatro tarefas, com duas concluídas e formulário para adicionar uma tarefa"></td><td><img src="docs/android.png" alt="As mesmas quatro tarefas no emulador Android"></td></tr>
</table>

## Do curso à versão de portfólio

Desenvolvi a API original nos dias 22 e 23 de janeiro de 2023, durante o curso 7196. O [histórico da API original](https://github.com/ddcsilva/Curso-Balta-7196/commits/3035e3174dfa78e50967393e2f16e699faa26fed/) reúne os 55 commits desse estudo. As senhas locais do SQL Server foram removidas dos arquivos de configuração.

Os quatro commits da versão de portfólio usam 23 de janeiro de 2023 como data de referência do curso. Em dezembro de 2026, migrei a API para .NET 10 e adotei SQLite para facilitar a demonstração local. Reimplementei os fluxos dos clientes web e mobile com uma nova interface e adaptei os dois ao contrato em português da API.

| Curso no balta.io | Código do curso | O que usei nesta versão |
| --- | --- | --- |
| [API com ASP.NET Core, CQRS e EF Core](https://balta.io/courses/todo-app-api-com-aspnet-core-cqrs-e-ef-core) | [7196](https://github.com/balta-io/7196) | [ASP.NET Core 10 e EF Core](api) com SQLite, separação entre comandos e consultas e filtragem por usuário |
| [Frontend com Angular 9 e Firebase](https://balta.io/courses/todo-app-frontend-angular-firebase) | [7197](https://github.com/balta-io/7197) | [Angular 21](web) com componentes standalone, signals, HttpClient e Vitest |
| [Mobile com Flutter, MobX e Firebase](https://balta.io/courses/todo-app-mobile-flutter-mobx-firebase) | [7198](https://github.com/balta-io/7198) | [Flutter e Dart](mobile) com Material, estado local via `setState`, repositório HTTP e testes de widgets |

Também corrigi dois problemas da primeira versão. Editar o título criava uma segunda tarefa e reabrir uma tarefa a mantinha concluída. Os [testes do handler](api/Todo.Domain.Tests/HandlerTests/AlterarTarefaTests.cs) cobrem essas correções e verificam que um usuário não consegue editar a tarefa de outro.

## Possíveis melhorias

As propostas abaixo estão em ordem de prioridade.

1. **Testar o login e o isolamento entre contas.** Usar o emulador do Firebase Authentication com duas contas e um banco SQLite temporário. Conferir pela API se cada conta só consegue listar, editar e concluir as próprias tarefas.
2. **Publicar uma demonstração online.** Oferecer dados de exemplo isolados por visitante e uma forma de reiniciá-los. Manter a conta compartilhada restrita à execução local.
3. **Sincronizar celular e navegador.** Usar SignalR para refletir as alterações nos dois clientes sem clicar em Atualizar. Recarregar a lista quando a conexão voltar.
4. **Permitir reagendar tarefas.** Incluir a data na edição e testar os filtros Hoje e Amanhã quando o dispositivo e o servidor estão em fusos diferentes.
5. **Evoluir o banco com migrações do EF Core.** Substituir `EnsureCreated` por migrações e testar a atualização de uma base SQLite já preenchida, preservando as tarefas existentes.

## Executar a demonstração

Testei o projeto no Linux com .NET SDK 10, Node.js 24, npm 11, Flutter 3.50.4, Dart 3.14.4, Bash e Python 3. Para clonar e iniciar os serviços, use os comandos abaixo.

```bash
git clone https://github.com/ddcsilva/Curso-Balta-7196.git
cd Curso-Balta-7196
./demo.sh
```

O script restaura as dependências, compila os projetos e inicia os serviços. Use Ctrl+C para encerrar.

- [Angular](http://127.0.0.1:4297)
- [Flutter Web](http://127.0.0.1:8098)
- [Estado da API](http://127.0.0.1:5196/health)

O perfil local usa uma conta compartilhada, aceita conexões de loopback e grava em `api/Todo.Domain.Api/todo.db`. A primeira execução começa com a lista vazia. Os filtros **Hoje**, **Amanhã** e **Todas** incluem as tarefas concluídas. Use o botão de atualizar para buscar mudanças feitas em outro dispositivo.

### Android

Com a API em execução e um emulador aberto, use os comandos abaixo na pasta `mobile`. Substitua `ID_DO_EMULADOR` pelo identificador exibido por `flutter devices`.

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

O [GitHub Actions](.github/workflows/ci.yml) executa a verificação a cada pull request e a cada envio para a branch `main`. O badge no topo mostra o resultado da `main` e leva ao histórico das execuções.

Execute `./verificar.sh` para compilar a solução e rodar os testes de domínio, componente Angular, widget Flutter e comunicação HTTP. O script também executa a análise estática do Flutter e gera os dois builds web.

## Autenticação opcional

O login com Google via Firebase é opcional no desenvolvimento. Fora do ambiente de desenvolvimento, a API exige o identificador do projeto. A demonstração local não deve ser exposta na rede.

1. Habilite o provedor Google no Firebase Authentication e registre os aplicativos. Autorize o domínio de desenvolvimento usado no navegador.
2. Inicie a API com `Firebase__ProjectId=seu-projeto dotnet run --project api/Todo.Domain.Api`. A API valida o token do Firebase e usa o identificador do usuário nas consultas.
3. No Angular, salve a configuração pública do app web do Firebase em `web/public/firebase.json`, em formato JSON, e inicie com `npm start` na pasta `web`.
4. No Flutter, use `--dart-define-from-file=firebase.local.json` com as chaves `FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_APP_ID` e `FIREBASE_SENDER_ID` do app da plataforma. No Android, registre a assinatura de depuração e inclua `GOOGLE_SERVER_CLIENT_ID` com o ID OAuth do cliente web.

Os dois arquivos locais de configuração ficam fora do Git. Nunca inclua uma chave de conta de serviço nos clientes.

A validação local cobriu Android, Angular, Flutter Web e a rejeição de requisições sem token no modo Firebase. O login com uma conta real e a compilação iOS permanecem sem validação.
