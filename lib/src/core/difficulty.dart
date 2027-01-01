/// Board sizes the player can choose from.
enum Difficulty {
  easy(3, 'Easy (3×3)'),
  medium(4, 'Medium (4×4)'),
  hard(5, 'Hard (5×5)');

  const Difficulty(this.boardSize, this.displayName);

  /// Number of rows (and columns) of the board.
  final int boardSize;

  /// Label shown in the UI.
  final String displayName;

  static const Difficulty defaultValue = Difficulty.medium;

  /// The difficulty stored as [index], or [defaultValue] for unknown values.
  static Difficulty fromIndex(int? index) =>
      index != null && index >= 0 && index < values.length
      ? values[index]
      : defaultValue;
}
