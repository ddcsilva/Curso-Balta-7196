# Em dia no navegador

Use Node 24 e npm 11. Com a [API em execução](../README.md), rode `npm ci` e `npm start`. Abra http://127.0.0.1:4297.

O serviço em [data.service.ts](src/app/data.service.ts) centraliza as chamadas HTTP. O componente [App](src/app/app.ts) mantém a lista em um signal e calcula filtros e progresso a partir dela.

Use `npm test -- --watch=false` para os testes e `npm run build` para gerar os arquivos em `dist/web/browser`.
