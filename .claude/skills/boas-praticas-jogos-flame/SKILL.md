---
name: "boas-praticas-jogos-flame"
description: "Use quando criar, alterar ou revisar código de jogo em Flutter com Flame: game loop, física, colisões, entrada, estado, overlays, desempenho ou testes."
---

# Boas práticas para jogos em Flutter + Flame

## Princípio central
O jogo roda em quadros de duração variável. Todo código deve continuar correto com um quadro lento, com dois eventos no mesmo quadro e com a entrada chegando em qualquer estado.

## Referência rápida

| Área | Faça | Evite |
| --- | --- | --- |
| Game loop | Multiplicar movimento por `dt` e limitar o `dt` máximo | Mover um valor fixo por quadro |
| Física | Definir velocidade máxima | Aceleração acumulada sem teto |
| Colisão | Forçar o sentido com `.abs()` | Apenas inverter o sinal |
| Remoção | Lembrar que é adiada; filtrar `isRemoving` ao contar | Confiar no total logo após `removeFromParent()` |
| Entrada | Tratar tipo de evento e estado do jogo | `query<T>().first` sem saber se existe |
| Estado | Um único dono, com transições explícitas | Estado duplicado entre jogo e interface |
| Pausa | Chamar `pauseEngine()` e `resumeEngine()` | Só mostrar um overlay |
| Overlays | Gerar os nomes a partir de um enum | Strings soltas repetidas |
| Coordenadas | Respeitar o `anchor` ao limitar posições | `clamp(0, largura)` em componente centralizado |
| Configuração | Constantes nomeadas em um só lugar | Números mágicos espalhados |

## Organização
- `components/`: entidades do jogo (bola, raquete, bloco).
- `game/`: classe do jogo, regras e estado.
- `ui/`: overlays e widgets Flutter.
- `config/`: dimensões, velocidades, vidas.
- Regras puras (pontuação, vitória, limites) ficam em funções sem dependência de renderização.
- Cada componente cuida do próprio movimento; o jogo coordena regras e transições.

## Desempenho
- Não crie `Paint`, `Vector2` ou listas dentro de `update` e `render` sem necessidade.
- Carregue imagens e áudio em `onLoad`, antes da partida.
- Libere listeners, timers e notifiers quando o dono for descartado.
- Meça em modo profile antes de otimizar.

## Exemplo: movimento contínuo, limitado e testável
O jogo precisa usar `HasKeyboardHandlerComponents`. A raquete usa `anchor: Anchor.center`.

```dart
/// Regra pura: mantém o componente inteiro dentro da arena.
double limitarX(double x, double largura, double larguraArena) =>
    x.clamp(largura / 2, larguraArena - largura / 2).toDouble();

class Bat extends PositionComponent with KeyboardHandler {
  Bat({required super.position, required super.size, required this.larguraArena})
      : super(anchor: Anchor.center);

  static const velocidade = 600.0; // unidades por segundo
  static const dtMaximo = 1 / 30; // evita saltos após travadas

  final double larguraArena;
  double _direcao = 0;

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    final esquerda = keysPressed.contains(LogicalKeyboardKey.arrowLeft);
    final direita = keysPressed.contains(LogicalKeyboardKey.arrowRight);
    _direcao = (direita ? 1.0 : 0.0) - (esquerda ? 1.0 : 0.0);
    return true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final passo = _direcao * velocidade * math.min(dt, dtMaximo);
    position.x = limitarX(position.x + passo, size.x, larguraArena);
  }
}
```

## Testes
- Teste regras puras com `flutter_test`.
- Para componentes e ciclo de vida, use o pacote `flame_test`.
- Cubra os casos de borda: dois eventos no mesmo quadro, `dt` grande, entrada antes do início, reinício durante pausa.
- Ao corrigir um bug, escreva primeiro o teste que falha.

```dart
test('a raquete não sai da arena', () {
  expect(limitarX(-50, 100, 800), 50);
  expect(limitarX(900, 100, 800), 750);
});
```

## Antes de concluir
- [ ] `flutter analyze` sem avisos
- [ ] `flutter test` passando
- [ ] Jogado com teclado e toque
- [ ] Pausa, derrota, vitória e reinício conferidos
- [ ] Telas pequenas conferidas (texto e botões legíveis)
