# Sand Sort (iOS / SwiftUI)

Jogo estilo "sand sort" para iOS feito em SwiftUI.

## Como funciona
- 8 garrafas no total.
- Cada garrafa é preenchida com camadas de areia colorida em porcentagens aleatórias (múltiplos de 5%), totalizando 100% por garrafa.
- O objetivo é despejar a areia entre as garrafas até que cada garrafa fique preenchida com **uma única cor** (ou vazia).
- Você só pode despejar:
  - em uma garrafa vazia, ou
  - sobre areia da **mesma cor** que está no topo.
- A quantidade despejada é limitada pelo espaço livre da garrafa de destino.

## Estrutura do projeto
- `SandSortGame/SandSortGameApp.swift` — entry point do app.
- `SandSortGame/Models/SandColor.swift` — cores disponíveis.
- `SandSortGame/Models/Bottle.swift` — modelo da garrafa/camadas.
- `SandSortGame/Models/GameModel.swift` — lógica do jogo (geração de nível, movimentos, desfazer, vitória).
- `SandSortGame/Views/BottleView.swift` — desenho da garrafa e das camadas.
- `SandSortGame/Views/ContentView.swift` — tela principal do jogo.
- `project.yml` — spec do XcodeGen para gerar o `.xcodeproj`.
- `.github/workflows/ios-build.yml` — workflow para compilar no macOS (GitHub Actions).

## Como rodar (Xcode no macOS)
1. No macOS, gere o projeto com XcodeGen (o `.xcodeproj` não fica versionado):
   ```bash
   brew install xcodegen
   xcodegen generate
   open SandSortGame.xcodeproj
   ```
2. Selecione um **simulador de iPhone** (iOS 16+) no destino de execução e pressione `Cmd+R`. O Xcode cuida da assinatura ad-hoc automaticamente para simulador.

> **Não execute o binário `SandSortGame` direto no Terminal.** O artefato do GitHub Actions é um app de **iOS Simulator** (arm64-simulator), não um app macOS. Em Macs Apple Silicon, binários arm64 sem assinatura válida são mortos pelo sistema com `EXC_CRASH (SIGKILL (Code Signature Invalid))`, e mesmo assinado ele só funciona dentro do Simulador iOS.

## Dá para testar pelo Codespaces (sem abrir Xcode)?
**Não dá para simular iPhone diretamente no Codespaces**, porque o Simulador iOS só existe no macOS/Xcode.

O que você *pode* fazer pelo Codespaces/GitHub:

1. **Compilar no GitHub Actions (macOS)**  
   - Já incluí o workflow `.github/workflows/ios-build.yml`.
   - Faça commit/push e rode o workflow (ou aguarde o push na `main`).
   - Ele gera o `.xcodeproj` com XcodeGen e compila para `iphonesimulator`.
   - O build publica o artefato `SandSortGame-simulator-app` (o `SandSortGame.app` para simulador).

2. **Rodar o `.app` do artefato no Simulador iOS (no Mac)**  
   - Baixe e extraia o artefato `SandSortGame-simulator-app` do Actions (o workflow já assina o app com assinatura ad-hoc).
   - Abra o Simulador e instale/lance o app:
     ```bash
     open -a Simulator
     xcrun simctl install booted /caminho/para/SandSortGame.app
     xcrun simctl launch booted com.example.sandsortgame
     ```
   - Se o Simulador ainda não estiver ligado: `xcrun simctl boot "iPhone 15"`.

3. **Rodar o `.app` em um simulador no navegador (serviço externo)**  
   - Baixe o artefato `SandSortGame-simulator-app` do Actions.
   - Envie o `.app` para um serviço como Appetize.io (upload manual) para testar no navegador.
   - Isso não executa o simulador dentro do Codespaces, mas permite testar sem abrir o Xcode localmente.

### Limitações
- Não é possível abrir o Simulator/iOS aqui no container Linux.
- Para depurar com hot-reload/Inspector do Xcode, você precisa de um Mac com Xcode.

> Observação: este ambiente não possui Xcode/Swift toolchain instalado, então a compilação iOS deve ser feita via GitHub Actions (macOS) ou em um Mac.
