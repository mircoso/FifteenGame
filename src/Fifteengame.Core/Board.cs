namespace Fifteengame.Core;

/// <summary>A tile that slid from one cell to another.</summary>
public readonly record struct TileMove(int Tile, int FromRow, int FromCol, int ToRow, int ToCol);

/// <summary>
/// Sliding-puzzle board. Tiles are numbered 1..Size²-1, 0 is the empty cell.
/// Solved state: tiles in ascending order with the empty cell bottom-right.
/// </summary>
public sealed class Board
{
    private readonly int[] _cells;

    public Board(int size)
    {
        if (size < 2)
            throw new ArgumentOutOfRangeException(nameof(size), size, "Board size must be at least 2.");

        Size = size;
        _cells = new int[size * size];
        Reset();
    }

    public int Size { get; }

    public int EmptyRow { get; private set; }

    public int EmptyCol { get; private set; }

    public int this[int row, int col] => _cells[Index(row, col)];

    public bool IsSolved
    {
        get
        {
            for (int i = 0; i < _cells.Length - 1; i++)
            {
                if (_cells[i] != i + 1)
                    return false;
            }
            return _cells[^1] == 0;
        }
    }

    /// <summary>Puts every tile back in its solved position.</summary>
    public void Reset()
    {
        for (int i = 0; i < _cells.Length - 1; i++)
            _cells[i] = i + 1;

        _cells[^1] = 0;
        EmptyRow = Size - 1;
        EmptyCol = Size - 1;
    }

    /// <summary>A cell can move when it shares a row or column with the empty cell.</summary>
    public bool CanMove(int row, int col) =>
        InBounds(row, col) &&
        (row == EmptyRow) != (col == EmptyCol);

    /// <summary>
    /// Slides the tapped tile, and every tile between it and the empty cell,
    /// one step towards the empty cell. Returns the moves in the order they
    /// must be applied (closest to the empty cell first); empty when illegal.
    /// </summary>
    public IReadOnlyList<TileMove> Move(int row, int col)
    {
        if (!CanMove(row, col))
            return [];

        var moves = new List<TileMove>();
        int rowStep = Math.Sign(row - EmptyRow);
        int colStep = Math.Sign(col - EmptyCol);

        while (EmptyRow != row || EmptyCol != col)
        {
            int fromRow = EmptyRow + rowStep;
            int fromCol = EmptyCol + colStep;
            int tile = _cells[Index(fromRow, fromCol)];

            _cells[Index(EmptyRow, EmptyCol)] = tile;
            _cells[Index(fromRow, fromCol)] = 0;
            moves.Add(new TileMove(tile, fromRow, fromCol, EmptyRow, EmptyCol));

            EmptyRow = fromRow;
            EmptyCol = fromCol;
        }

        return moves;
    }

    /// <summary>
    /// Shuffles with random legal moves, so the result is always solvable,
    /// and never leaves the board already solved.
    /// </summary>
    public void Shuffle(Random random, int? steps = null)
    {
        int count = steps ?? Size * Size * 25;
        (int Row, int Col) previousEmpty = (-1, -1);

        do
        {
            for (int i = 0; i < count; i++)
            {
                var neighbours = new List<(int Row, int Col)>(4);
                foreach (var (dr, dc) in Directions)
                {
                    var cell = (Row: EmptyRow + dr, Col: EmptyCol + dc);
                    // Do not immediately undo the previous step.
                    if (InBounds(cell.Row, cell.Col) && cell != previousEmpty)
                        neighbours.Add(cell);
                }

                var (row, col) = neighbours[random.Next(neighbours.Count)];
                previousEmpty = (EmptyRow, EmptyCol);
                Move(row, col);
            }
        }
        while (IsSolved);
    }

    /// <summary>Returns the cell currently holding <paramref name="tile"/>.</summary>
    public (int Row, int Col) Find(int tile)
    {
        int index = Array.IndexOf(_cells, tile);
        if (index < 0)
            throw new ArgumentOutOfRangeException(nameof(tile), tile, "No such tile on the board.");

        return (index / Size, index % Size);
    }

    private static readonly (int Dr, int Dc)[] Directions = [(-1, 0), (1, 0), (0, -1), (0, 1)];

    private bool InBounds(int row, int col) => row >= 0 && row < Size && col >= 0 && col < Size;

    private int Index(int row, int col)
    {
        if (!InBounds(row, col))
            throw new ArgumentOutOfRangeException($"Cell ({row},{col}) is outside a {Size}×{Size} board.");

        return row * Size + col;
    }
}
