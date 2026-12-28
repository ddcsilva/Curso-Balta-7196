# Em dia

[![Tests and builds on main](https://github.com/ddcsilva/em-dia/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/ddcsilva/em-dia/actions/workflows/ci.yml)
![ASP.NET Core 10](https://img.shields.io/badge/ASP.NET%20Core%2010-57606A?style=flat)
![Angular 21](https://img.shields.io/badge/Angular%2021-57606A?style=flat)
![Flutter](https://img.shields.io/badge/Flutter-57606A?style=flat)
![SQLite](https://img.shields.io/badge/SQLite-57606A?style=flat)

Em dia is a task planner for the browser and Android. Create a task in Angular, mark it complete in Flutter, then click **Atualizar** in the browser to see the change. Both clients use the same ASP.NET Core API.

I adapted André Baltieri’s [Todo App courses on balta.io](https://github.com/balta-io/7199) for this project. See the [course history](#course-history). The local demo uses SQLite so you can try both clients without setting up SQL Server or a Firebase account.

[Getting started](#getting-started) · [Usage](#usage) · [HTTP API](#http-api) · [Tests](#tests) · [Português](README.pt-BR.md)

![Angular task list with two of four tasks complete and a form for adding a task](docs/angular.png)

## Features

- Schedule a task and filter the list by **Hoje** (today), **Amanhã** (tomorrow) or **Todas** (all). Each view includes completed tasks.
- Rename a task, mark it complete or reopen it. Refresh the list to see edits from another device.
- Use the shared local account or [configure Firebase](#optional-authentication) for separate accounts.

## Tech stack

| Component | Technology | Role |
| --- | --- | --- |
| [API](api) | ASP.NET Core 10, EF Core and SQLite | Stores tasks and filters them by user and date |
| [Web](web) | Angular 21 and TypeScript | Displays the daily list and handles edits in the browser |
| [Android and web](mobile) | Flutter and Dart | Lets users manage the same tasks on a phone or in a second browser tab |

<a id="executar-a-demonstração"></a>

## Getting started

I tested the demo on Linux with .NET SDK 10, Node.js 24, npm 11, Flutter 3.50.4, Dart 3.14.4, Bash and Python 3. Leave `Firebase__ProjectId` unset for the demo.

```bash
git clone https://github.com/ddcsilva/em-dia.git
cd em-dia
./demo.sh
```

The script restores dependencies, builds the projects and starts [Angular](http://127.0.0.1:4297), [Flutter Web](http://127.0.0.1:8098) and the [API](http://127.0.0.1:5196/health). Press Ctrl+C to stop them.

The first run starts with an empty list. SQLite saves tasks in `api/Todo.Domain.Api/todo.db` between runs. The demo binds to loopback and shares one account across clients. Keep it local.

### Android

With the API running and an Android emulator open, run these commands from the repository root. Replace `EMULATOR_ID` with the ID from `flutter devices`.

```bash
cd mobile
flutter pub get
flutter devices
flutter run -d EMULATOR_ID
```

<img src="docs/android.png" width="270" alt="Flutter on the Android emulator showing the same four tasks as the Angular client">

The emulator connects to `http://10.0.2.2:5196` by default. From `mobile`, run `flutter build apk --debug` to generate `build/app/outputs/flutter-apk/app-debug.apk`. See the [mobile guide](mobile/README.md) for a physical device connected over USB.

<a id="desenvolvimento"></a>

### Development

To run the services individually, open a separate terminal at the repository root for each one.

| Service | Command |
| --- | --- |
| API | `dotnet run --project api/Todo.Domain.Api` |
| Angular | `cd web && npm ci && npm start` |
| Flutter Web | `cd mobile && flutter run -d chrome --web-port 8098` |

## Usage

1. Open Angular and Flutter Web side by side. In Angular, add **Revisar a API** with today's date.
2. Refresh the Flutter list and mark the task complete. In Angular, select **Atualizar** and check that the same task is now complete.
3. Reopen the task in Angular. After refreshing Flutter, you should see one open task with the original title.

You can also run this example with the [Android emulator](#android).

<a id="contrato-http"></a>

## HTTP API

Check whether the API is running in demo mode.

```bash
curl http://127.0.0.1:5196/health
```

```json
{"status":"ok","demo":true}
```

The API identifies the user from the session. The examples use the same Portuguese field names as both clients.

| Method | Path | Request body or result |
| --- | --- | --- |
| GET | `/v1/todos` | All tasks for the current user |
| GET | `/v1/todos/concluidas` or `/v1/todos/nao-concluidas` | Completed or open tasks. Append `/hoje` or `/amanha` to filter by day. |
| POST | `/v1/todos` | `{"titulo":"Revisar a API","data":"2026-12-26"}` |
| PUT | `/v1/todos` | `{"id":"<uuid>","titulo":"Revisar os testes"}` |
| PUT | `/v1/todos/marcar-como-concluida` or `/v1/todos/marcar-como-nao-concluida` | `{"id":"<uuid>"}` |

## Technical decisions

**Keep the selected date.** Both clients send the calendar date without converting it to UTC. This keeps a task on the day the user chose. The [API](api/Todo.Domain.Api/Controllers/TodoController.cs) uses the server’s calendar for **Hoje** and **Amanhã**, so those filters may differ from the device’s local day around midnight.

**Share the list through the API.** Angular and Flutter read from the same database through HTTP. After editing on another device, refresh the list to see the change. Live updates are on the [roadmap](#roadmap).

<a id="testes"></a>

## Tests

Run `./verificar.sh` from the repository root. It builds the .NET solution, runs domain, Angular component, Flutter widget and HTTP tests, analyzes the Flutter code and builds both web clients.

[GitHub Actions](.github/workflows/ci.yml) runs the same checks on pull requests and pushes to `main`. The badge at the top links to the workflow history and shows the status of `main`.

<a id="autenticação-opcional"></a>

## Optional authentication

Google sign-in through Firebase is optional in development. Outside development, the API requires a Firebase project ID. It validates the Firebase token and scopes queries to the signed-in user.

<details>
<summary>Configure Firebase for the API, Angular and Flutter</summary>

1. Enable Google in Firebase Authentication, register the apps and authorize the development domain used by the browser.
2. Start the API with `Firebase__ProjectId=your-project dotnet run --project api/Todo.Domain.Api`.
3. Save the public Firebase web app configuration as JSON in `web/public/firebase.json`. Run `npm start` from `web`.
4. In Flutter, pass `--dart-define-from-file=firebase.local.json` with the platform app’s `FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_APP_ID` and `FIREBASE_SENDER_ID`. For Android, register the debug signing fingerprint and set `GOOGLE_SERVER_CLIENT_ID` to the web client’s OAuth ID.

Git ignores both local configuration files. Never include a service account key in either client.

</details>

I verified Angular, Flutter Web and Android locally and confirmed that the API rejects requests without a token in Firebase mode. I have yet to verify sign-in with a real Google account or build for iOS.

<a id="do-curso-à-versão-de-portfólio"></a>

## Course history

I developed the original API on January 22–23, 2023, during course 7196. The [original API history](https://github.com/ddcsilva/em-dia/commits/3035e3174dfa78e50967393e2f16e699faa26fed/) contains 55 commits from that work. I removed local SQL Server passwords from the configuration files.

I modernized the project in December 2026. The four commits for that work use January 23, 2023 as the course reference date. I migrated the API to .NET 10 and SQLite, redesigned both clients and adapted their workflows to the API’s Portuguese routes and field names.

| balta.io course | Course source | Current implementation |
| --- | --- | --- |
| [ASP.NET Core, CQRS and EF Core](https://balta.io/courses/todo-app-api-com-aspnet-core-cqrs-e-ef-core) | [7196](https://github.com/balta-io/7196) | [ASP.NET Core 10 and EF Core](api) with SQLite, separate commands and queries, and per-user filtering |
| [Angular 9 and Firebase](https://balta.io/courses/todo-app-frontend-angular-firebase) | [7197](https://github.com/balta-io/7197) | [Angular 21](web) with standalone components, signals, HttpClient and Vitest |
| [Flutter, MobX and Firebase](https://balta.io/courses/todo-app-mobile-flutter-mobx-firebase) | [7198](https://github.com/balta-io/7198) | [Flutter and Dart](mobile) with Material, local state via `setState`, an HTTP repository and widget tests |

I also fixed two bugs. Renaming a task used to create a duplicate, and reopening a task left it marked complete. The [handler tests](api/Todo.Domain.Tests/HandlerTests/AlterarTarefaTests.cs) cover both fixes and check that one user cannot edit another user’s task.

<a id="possíveis-melhorias"></a>

## Roadmap

Proposed improvements in priority order

1. **Test account isolation.** Use the Firebase Authentication emulator, two accounts and a temporary SQLite database to verify that each account can only list, edit and complete its own tasks through the API.
2. **Publish an online demo.** Give each visitor isolated sample data and a reset option. Keep the shared account local.
3. **Sync clients with SignalR.** Show changes without a manual refresh and reload the list after reconnecting.
4. **Support rescheduling.** Make the date editable and test **Hoje** and **Amanhã** when the device and server use different time zones.
5. **Adopt EF Core migrations.** Replace `EnsureCreated` and test upgrades against an existing SQLite database to ensure saved tasks survive the upgrade.
