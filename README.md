<div align="justify">

<p align="center"><img src="docs/icone.png" width="128" alt="Ícone do ClickFix"></p>

# ClickFix: clique direito no Apple Mouse com fio (OpenCore Legacy Patcher)

[![macOS 15+](https://img.shields.io/badge/macOS-15%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Intel x86_64](https://img.shields.io/badge/arquitetura-Intel%20x86__64-0071C5)](#download-e-instalação)
[![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)](https://www.swift.org)
[![Versão 1.0](https://img.shields.io/badge/vers%C3%A3o-1.0-d5333b)](#download-e-instalação)
[![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-2ea44f)](LICENSE)

Aplicativo de barra de menus para macOS que ativa o **clique secundário no lado direito do Apple Mouse com fio**
(Mighty Mouse) e o mantém ativo, mesmo depois de o mouse ser desconectado e conectado outra vez.

> [!IMPORTANT]
> **Usa o [OpenCore Legacy Patcher](https://github.com/dortania/OpenCore-Legacy-Patcher)?** Este aviso é para você.
> O ClickFix foi desenvolvido em um iMac 2015 com macOS Sequoia instalado pelo OpenCore Legacy Patcher, um sistema
> que a Apple não oferece oficialmente para esse modelo. Se o lado direito do seu Apple Mouse com fio faz o clique comum,
> o ClickFix foi feito para esse caso. Outros modelos de Mac e versões do OpenCore Legacy Patcher não foram testados.

## Sumário

- [O problema](#o-problema)
- [Como o ClickFix resolve](#como-o-clickfix-resolve)
- [Download e instalação](#download-e-instalação)
- [Uso](#uso)
- [Compilar pelo código](#compilar-pelo-código)
- [Arquitetura](#arquitetura)
- [Limitações](#limitações)
- [Autor](#autor)
- [Licença](#licença)

## O problema

No Apple Mouse com fio, o botão direito pode fazer o mesmo clique do esquerdo, e o macOS volta ao ajuste que
tem guardado quando o mouse é reconectado. Sem o clique secundário, os menus de contexto ficam inacessíveis pelo mouse.

## Como o ClickFix resolve

O mouse é atendido por um driver da própria Apple (classe `AppleHIDMouse`), que distribui a função dos botões
dentro do kernel, antes de qualquer aplicativo receber o clique. Em vez de interceptar eventos, o ClickFix muda
a função do lado direito (`Button2`) diretamente nesse driver.

- **Aplica e confere:** grava o valor e lê de volta para confirmar que o mouse aceitou.
- **Reaplica sozinho:** verifica a cada 3 segundos, o que cobre a reconexão do cabo.
- **Não intercepta cliques:** não monitora o que você faz e não usa a permissão de Acessibilidade.
- **Desfaz ao sair:** o mouse volta ao ajuste do macOS.

```mermaid
flowchart LR
    U[Menu ou Ajustes] --> M[AppModel]
    T((A cada 3 s)) --> M
    M --> D[MouseDriver]
    D -->|IOKit: Button2| K[AppleHIDMouse<br/>driver no kernel]
```

## Download e instalação

| Sistema | Arquivo |
|---|---|
| macOS 15 ou mais novo, processador Intel | [**ClickFix.dmg**](https://github.com/evandrosantos-codes/clickfix-mouse-macos/raw/main/executaveis/ClickFix.dmg) (0,5 MB) |

1. Abra o `ClickFix.dmg` e arraste o **ClickFix** para a pasta **Aplicativos**.
2. Abra o ClickFix. A assinatura é local, sem certificado pago da Apple, então o macOS pode bloquear a primeira
   abertura. Nesse caso, vá em **Ajustes do Sistema → Privacidade e Segurança → Abrir Mesmo Assim**.
3. Na janela que aparece, ligue **Abrir com o Mac** se quiser que ele inicie junto com o computador.

## Uso

O ClickFix fica na barra de menus, sem ícone no Dock. O ícone de mouse preenchido indica que está ligado.

| Item | Função |
|---|---|
| Clique secundário no lado direito | Liga ou desliga. Desligado, os dois lados fazem o clique comum |
| Ajustes… | Abre a janela com o estado do mouse e a opção **Abrir com o Mac** |
| Sair do ClickFix | Encerra e devolve o mouse ao ajuste do macOS |

Na primeira execução a janela abre sozinha. Depois, abra o aplicativo de novo ou use **Ajustes…**.

## Compilar pelo código

Bastam as Command Line Tools (`xcode-select --install`), sem o Xcode completo.

```bash
git clone https://github.com/evandrosantos-codes/clickfix-mouse-macos.git
cd clickfix-mouse-macos
./build.sh
```

O script compila para a arquitetura do próprio Mac, gera o ícone, assina o aplicativo e cria o `ClickFix.dmg`.

## Arquitetura

| Arquivo | Responsabilidade |
|---|---|
| `Sources/main.swift` | Ícone na barra de menus, menu e janela |
| `Sources/AppModel.swift` | Estado, reaplicação periódica e abertura com o Mac (`SMAppService`) |
| `Sources/MouseDriver.swift` | Leitura e escrita no driver pelo IOKit |
| `Sources/SettingsView.swift` | Janela de ajustes em SwiftUI |
| `Resources/` | `Info.plist` e gerador do ícone |
| `build.sh` | Compilação, assinatura e criação do `.dmg` |

## Limitações

- Funciona com mouses atendidos pelo driver `AppleHIDMouse`, como o Apple Mouse com fio. Não se aplica ao Magic Mouse nem a mouses de outras marcas.
- O `.dmg` publicado é para Macs Intel. Em Apple Silicon é preciso compilar pelo código, e essa combinação não foi testada.
- Depende de um comportamento interno do driver da Apple, que pode mudar em versões futuras do macOS.

## Palavras-chave

OpenCore Legacy Patcher · OpenCore-Patcher · OCLP · macOS Sequoia em Mac antigo · iMac 2015 · Apple Mouse com fio · Mighty Mouse ·
clique direito não funciona · botão direito · clique secundário

**In English:** right click not working on wired Apple Mouse (Mighty Mouse) · secondary click fix · macOS Sequoia · OpenCore Legacy Patcher (OCLP).

## Autor

**Evandro Santos** (@nanostudio).

## Licença

Distribuído sob a licença [MIT](LICENSE): uso, modificação e distribuição livres, mantendo o crédito ao autor.

</div>
