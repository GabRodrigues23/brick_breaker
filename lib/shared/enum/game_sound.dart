enum GameSound {
  bat('bat.wav'),
  wall('wall.wav'),
  brick('brick.wav'),
  powerUp('power_up.wav'),
  lostLife('lost_life.wav'),
  win('win.wav'),
  gameOver('game_over.wav');

  final String file;
  const GameSound(this.file);
}
