# Em dia

[![Testes e builds na main](https://github.com/ddcsilva/em-dia/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/ddcsilva/em-dia/actions/workflows/ci.yml)
![ASP.NET Core 10](https://img.shields.io/badge/ASP.NET%20Core%2010-57606A?style=flat)
![Angular 21](https://img.shields.io/badge/Angular%2021-57606A?style=flat)
![Flutter](https://img.shields.io/badge/Flutter-57606A?style=flat)
![SQLite](https://img.shields.io/badge/SQLite-57606A?style=flat)

Em dia é uma agenda de tarefas para o navegador e o Android. Crie uma tarefa no Angular, marque-a como concluída no Flutter e clique em **Atualizar** no navegador para ver a mudança. Os dois clientes usam a mesma API em ASP.NET Core.

Adaptei os [cursos Todo App de André Baltieri na balta.io](https://github.com/balta-io/7199) para este projeto. Veja o [histórico dos cursos](#histórico-dos-cursos). A demonstração local usa SQLite e permite experimentar os dois clientes sem configurar o SQL Server ou criar uma conta no Firebase.

[Como começar](#como-começar) · [Exemplo de uso](#exemplo-de-uso) · [API HTTP](#api-http) · [Testes](#testes) · [English](README.md)

![Lista no Angular com duas das quatro tarefas concluídas e formulário para adicionar uma tarefa](docs/angular.png)

## Funcionalidades

- Agende uma tarefa e filtre a lista por **Hoje**, **Amanhã** ou **Todas**. Cada opção também mostra as tarefas concluídas.
- Renomeie, conclua ou reabra uma tarefa. Atualize a lista para ver as alterações feitas em outro dispositivo.
- Use a conta local compartilhada ou [configure o Firebase](#autenticação-opcional) para separar as contas.

## Tecnologias

| Componente | Tecnologia | Função |
| --- | --- | --- |
| [API](api) | ASP.NET Core 10, EF Core e SQLite | Armazena as tarefas e filtra por usuário e data |
| [Web](web) | Angular 21 e TypeScript | Exibe a lista diária e permite editar tarefas no navegador |
| [Android e web](mobile) | Flutter e Dart | Permite gerenciar as mesmas tarefas no celular ou em outra aba do navegador |

## Como começar

Testei a demonstração no Linux com o SDK do .NET 10, Node.js 24, npm 11, Flutter 3.50.4, Dart 3.14.4, Bash e Python 3. Para usar a demonstração, deixe a variável `Firebase__ProjectId` sem definir.

```bash
git clone https://github.com/ddcsilva/em-dia.git
cd em-dia
./demo.sh
```

O script restaura as dependências, compila os projetos e inicia o [Angular](http://127.0.0.1:4297), o [Flutter Web](http://127.0.0.1:8098) e a [API](http://127.0.0.1:5196/health). Pressione Ctrl+C para encerrar os três serviços.

Na primeira execução, a lista começa vazia. O SQLite preserva as tarefas em `api/Todo.Domain.Api/todo.db` entre as execuções. A demonstração aceita conexões apenas da própria máquina e compartilha uma conta entre os clientes. Mantenha esse modo restrito ao ambiente local.

### Android

Com a API em execução e um emulador Android aberto, execute os comandos a partir da raiz do repositório. Substitua `EMULATOR_ID` pelo identificador exibido por `flutter devices`.

```bash
cd mobile
flutter pub get
flutter devices
flutter run -d EMULATOR_ID
```

<img src="docs/android.png" width="270" alt="Flutter no emulador Android com as mesmas quatro tarefas do cliente Angular">

Por padrão, o emulador acessa `http://10.0.2.2:5196`. Na pasta `mobile`, execute `flutter build apk --debug` para gerar `build/app/outputs/flutter-apk/app-debug.apk`. Para usar um aparelho físico via USB, consulte o [guia do aplicativo móvel](mobile/README.md).

### Desenvolvimento

Para executar os serviços separadamente, abra um terminal na raiz do repositório para cada um.

| Serviço | Comando |
| --- | --- |
| API | `dotnet run --project api/Todo.Domain.Api` |
| Angular | `cd web && npm ci && npm start` |
| Flutter Web | `cd mobile && flutter run -d chrome --web-port 8098` |

## Exemplo de uso

1. Abra o Angular e o Flutter Web lado a lado. No Angular, adicione a tarefa **Revisar a API** com a data de hoje.
2. Atualize a lista no Flutter e marque a tarefa como concluída. No Angular, clique em **Atualizar** e confira se a mesma tarefa aparece como concluída.
3. Reabra a tarefa no Angular. Ao atualizar o Flutter, confira se há uma única tarefa aberta com o título original.

Também é possível fazer esse teste com o [emulador Android](#android).

## API HTTP

Verifique se a API está no modo de demonstração.

```bash
curl http://127.0.0.1:5196/health
```

```json
{"status":"ok","demo":true}
```

A API identifica o usuário pela sessão. Os exemplos usam os mesmos nomes de campos em português que os dois clientes.

| Método | Caminho | Corpo da requisição ou resultado |
| --- | --- | --- |
| GET | `/v1/todos` | Todas as tarefas do usuário atual |
| GET | `/v1/todos/concluidas` ou `/v1/todos/nao-concluidas` | Tarefas concluídas ou pendentes. Acrescente `/hoje` ou `/amanha` para filtrar por dia. |
| POST | `/v1/todos` | `{"titulo":"Revisar a API","data":"2026-12-26"}` |
| PUT | `/v1/todos` | `{"id":"<uuid>","titulo":"Revisar os testes"}` |
| PUT | `/v1/todos/marcar-como-concluida` ou `/v1/todos/marcar-como-nao-concluida` | `{"id":"<uuid>"}` |

## Decisões técnicas

**Preservar a data escolhida.** Os dois clientes enviam a data sem conversão para UTC. Isso mantém a tarefa no dia escolhido pelo usuário. A [API](api/Todo.Domain.Api/Controllers/TodoController.cs) usa o calendário do servidor para os filtros **Hoje** e **Amanhã**. Perto da meia-noite, a data do servidor pode diferir da data local do dispositivo.

**Compartilhar a lista pela API.** O Angular e o Flutter consultam o mesmo banco por meio de requisições HTTP. Após uma edição em outro dispositivo, atualize a lista para ver a mudança. A atualização em tempo real está entre as [melhorias planejadas](#melhorias-planejadas).

## Testes

Execute `./verificar.sh` na raiz do repositório. O script compila a solução .NET, executa os testes de domínio, de componentes Angular, de widgets Flutter e de HTTP, analisa o código Flutter e compila os dois clientes web.

O [GitHub Actions](.github/workflows/ci.yml) executa as mesmas verificações nos pull requests e nos envios para `main`. O selo no topo mostra o estado da branch `main` e leva ao histórico de execuções.

## Autenticação opcional

O login com o Google pelo Firebase é opcional no ambiente de desenvolvimento. Fora dele, a API exige o ID de um projeto Firebase, valida o token e restringe as consultas ao usuário autenticado.

<details>
<summary>Configurar o Firebase para a API, o Angular e o Flutter</summary>

1. Habilite o Google no Firebase Authentication, registre os aplicativos e autorize o domínio de desenvolvimento usado pelo navegador.
2. Inicie a API com `Firebase__ProjectId=your-project dotnet run --project api/Todo.Domain.Api`.
3. Salve a configuração pública do aplicativo web do Firebase em formato JSON em `web/public/firebase.json`. Execute `npm start` na pasta `web`.
4. No Flutter, passe `--dart-define-from-file=firebase.local.json` com os valores de `FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_APP_ID` e `FIREBASE_SENDER_ID` do aplicativo da plataforma. No Android, registre a impressão digital do certificado de depuração e defina `GOOGLE_SERVER_CLIENT_ID` com o ID OAuth do cliente web.

O Git ignora os dois arquivos de configuração local. Nunca inclua uma chave de conta de serviço em nenhum dos clientes.

</details>

Verifiquei o Angular, o Flutter Web e o Android localmente e confirmei que a API rejeita requisições sem token no modo Firebase. Ainda preciso validar o login com uma conta real do Google e compilar para iOS.

## Histórico dos cursos

Desenvolvi a API original em 22 e 23 de janeiro de 2023, durante o curso 7196. O [histórico original da API](https://github.com/ddcsilva/em-dia/commits/3035e3174dfa78e50967393e2f16e699faa26fed/) reúne 55 commits dessa etapa. Removi as senhas locais do SQL Server dos arquivos de configuração.

Modernizei o projeto em dezembro de 2026. Os quatro commits dessa etapa usam 23 de janeiro de 2023 como data de referência do curso. Migrei a API para .NET 10 e SQLite, redesenhei os dois clientes e adaptei os fluxos às rotas e aos campos em português da API.

| Curso da balta.io | Código do curso | Implementação atual |
| --- | --- | --- |
| [ASP.NET Core, CQRS e EF Core](https://balta.io/courses/todo-app-api-com-aspnet-core-cqrs-e-ef-core) | [7196](https://github.com/balta-io/7196) | [ASP.NET Core 10 e EF Core](api) com SQLite, separação entre comandos e consultas e filtros por usuário |
| [Angular 9 e Firebase](https://balta.io/courses/todo-app-frontend-angular-firebase) | [7197](https://github.com/balta-io/7197) | [Angular 21](web) com componentes independentes, signals, HttpClient e Vitest |
| [Flutter, MobX e Firebase](https://balta.io/courses/todo-app-mobile-flutter-mobx-firebase) | [7198](https://github.com/balta-io/7198) | [Flutter e Dart](mobile) com Material, estado local via `setState`, um repositório HTTP e testes de widgets |

Também corrigi dois problemas. Renomear uma tarefa criava uma cópia e reabrir uma tarefa a mantinha como concluída. Os [testes do manipulador de comandos](api/Todo.Domain.Tests/HandlerTests/AlterarTarefaTests.cs) cobrem as duas correções e verificam se um usuário consegue editar indevidamente a tarefa de outro.

## Melhorias planejadas

Em ordem de prioridade

1. **Testar o isolamento das contas.** Usar o emulador do Firebase Authentication, duas contas e um banco SQLite temporário para verificar se cada conta só consegue listar, editar e concluir as próprias tarefas pela API.
2. **Publicar uma demonstração online.** Oferecer dados de exemplo isolados para cada visitante e uma opção de reinício. Manter a conta compartilhada restrita ao ambiente local.
3. **Sincronizar os clientes com SignalR.** Mostrar mudanças sem atualização manual e recarregar a lista após a reconexão.
4. **Permitir o reagendamento.** Tornar a data editável e testar **Hoje** e **Amanhã** com o dispositivo e o servidor em fusos diferentes.
5. **Adotar migrações do EF Core.** Substituir `EnsureCreated` e testar a atualização de um banco SQLite existente para garantir que as tarefas sejam preservadas.
