enum HeartType {
  empty(0),
  full(1),
  half(2),
  special(3);

  final int rowIndex;
  const HeartType(this.rowIndex);
}
