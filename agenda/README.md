# Agenda Simples para iOS

Este projeto é uma agenda simples em SwiftUI para iOS com suporte a lembretes por dia.

## Recursos
- Lista de lembretes
- Adicionar aviso com título e data
- Excluir lembretes
- Marcar lembretes como concluídos
- Notificações locais para a data do lembrete

## Como usar
1. Abra o Xcode.
2. Crie um projeto novo de app iOS usando SwiftUI.
3. Substitua ou adicione os arquivos Swift abaixo no projeto.
4. Execute no simulador ou dispositivo.

## Arquivos
- `AgendaApp.swift` - ponto de entrada do app.
- `ContentView.swift` - interface principal.
- `ReminderModel.swift` - modelo de lembretes e persistência.
- `NotificationManager.swift` - gestão de notificações locais.

## Observações
- O app pede permissão para enviar notificações.
- No simulador, as notificações podem ser exibidas apenas quando o app não estiver em primeiro plano.
- Para testar no dispositivo físico, autorize as notificações nas configurações do app.
