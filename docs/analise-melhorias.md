# Brick Breaker: melhorias do código

Análise de 03/12/2026.

O mais urgente é que **vidas e pausa ainda não funcionam**, e há alguns bugs que afetam a partida.

Foram analisados o código em `lib/`, as configurações principais e o sprite dos corações. A análise é só de leitura: o jogo não foi executado e nada foi alterado.

## Bugs (corrigir primeiro)

1. **Corações provavelmente invisíveis** (`heart_sprite.dart`). O widget recorta a coluna 0 do `heart.png`, que é transparente. Os desenhos estão na coluna do meio (x de 33 a 67 px). Falta deslocar também no eixo X (`-size`) ou recortar a imagem.
2. **Não existem 3 vidas** (`ball.dart:51`). Quando a bola cai, o jogo vai direto para `lost`, e `game.lives` nunca diminui.
3. **Seta antes de começar gera erro** (`brick_breaker.dart:119,121`). `query<Bat>().first` lança `StateError` quando não há raquete, como na tela inicial ou após vencer.
4. **Cada toque na seta move duas vezes** (`onKeyEvent`). Não há filtro por tipo de evento, então pressionar e soltar disparam o movimento. Cada passo (`batStep`) ainda é metade da tela.
5. **Vitória pode não ser detectada** (`brick.dart:26`). Se a bola acertar os dois últimos blocos no mesmo frame, ambos ainda contam 2, porque a remoção é adiada. O jogo fica sem blocos e sem fim. Uma saída é contar só os que têm `!isRemoving` e vencer quando chegar a 0.
6. **Raquete sai metade da tela** (`bat.dart:34,40`). O `clamp(0, width)` ignora a âncora central. O correto é de `size.x / 2` até `width - size.x / 2`.
7. **Bola pode atravessar paredes** (`ball.dart:70`). A velocidade cresce 3% por bloco, sem limite, de 400 até cerca de 1700 unidades/s. A 30 fps, perto do fim, ela anda mais que o próprio diâmetro por frame. Limite a velocidade e o `dt`.
8. **Bola pode "grudar"** na raquete ou na parede. Inverter com `-velocity.y` é frágil; force o sentido com `.abs()`. Dois blocos no mesmo frame também invertem duas vezes e se anulam.

## Pausa e arquitetura

- **A pausa é inalcançável.** Nada chama `pauseGame()`, e os callbacks `onResetGame`, `onPauseEngine` e `onResumeEngine` nunca são atribuídos.
- **Ligar só o botão não basta:**
  - `game_page.dart` usa os nomes `hud`, `pause` e `win`, que não estão registrados (os registrados são `paused` e `won`). Em modo debug, o Flame [falha em um `assert`](https://raw.githubusercontent.com/flame-engine/flame/main/packages/flame/lib/src/game/overlay_manager.dart) com overlay desconhecido.
  - Definir `playState = paused` não para o motor.
  - Tocar fora dos botões ou apertar espaço reiniciaria a partida.
- **Há dois donos do estado:** `BrickBreaker` e `GameViewModel` guardam estado e vidas separadamente. A recomendação é escolher um só. A opção mais simples é manter o `BrickBreaker` e remover o ViewModel.
- **Lógica morta ou errada no ViewModel:** há um `if` vazio, e `loseLife()` só encerraria na quarta perda.

## Experiência de jogo

- **Arrastar** só funciona começando em cima da raquete, que é muito pequena no celular. Trate o arraste na tela toda.
- **Botão "REINICIAR"** é branco sobre fundo bege, quase invisível.
- **Overlays** são reduzidos junto com o jogo pelo `FittedBox`, e os botões podem ficar com cerca de 20 px de altura.
- **Idiomas misturados:** "TAP TO PLAY" e "CONTINUAR".
- **Teclado:** mover a raquete continuamente enquanto a tecla está pressionada ficaria mais fluido.

## Qualidade e publicação

- **Testes:** não há pasta `test/`. Comece por vidas, vitória e limites da raquete.
- **Organização:** `Ball`, `Bat` e `Brick` são componentes do jogo, não "models". O número de vidas (3) está repetido em vários lugares.
- **Limpeza:** simplificar os `if` redundantes da colisão com blocos e corrigir `heigth`.
- **Fonte:** incluir a Press Start 2P nos assets, para não depender de download na primeira execução.
- **Antes de publicar:** trocar `com.example.brick_breaker`, a assinatura de debug no release e os textos padrão do README e da web.

## Ordem sugerida

1. Bugs pequenos e isolados: itens 1, 3, 4, 5 e 6.
2. Definir o dono único do estado.
3. Implementar vidas e pausa sobre essa base.
4. Ajustar a física, depois power-ups e som (já nos TODOs do código).
