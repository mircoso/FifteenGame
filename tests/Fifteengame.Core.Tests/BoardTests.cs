using Fifteengame.Core;

namespace Fifteengame.Core.Tests;

public class BoardTests
{
    [Theory]
    [InlineData(3)]
    [InlineData(4)]
    [InlineData(5)]
    public void New_board_is_solved_with_empty_cell_bottom_right(int size)
    {
        var board = new Board(size);

        Assert.True(board.IsSolved);
        Assert.Equal(size - 1, board.EmptyRow);
        Assert.Equal(size - 1, board.EmptyCol);
        Assert.Equal(0, board[size - 1, size - 1]);
        Assert.Equal(1, board[0, 0]);
    }

    [Fact]
    public void Moving_adjacent_tile_slides_it_into_empty_cell()
    {
        var board = new Board(3);

        var moves = board.Move(2, 1);

        var move = Assert.Single(moves);
        Assert.Equal(new TileMove(8, 2, 1, 2, 2), move);
        Assert.Equal(8, board[2, 2]);
        Assert.Equal(0, board[2, 1]);
        Assert.False(board.IsSolved);
    }

    [Fact]
    public void Moving_distant_tile_in_same_row_slides_whole_segment()
    {
        var board = new Board(4);

        var moves = board.Move(3, 0);

        Assert.Equal(
            [new TileMove(15, 3, 2, 3, 3), new TileMove(14, 3, 1, 3, 2), new TileMove(13, 3, 0, 3, 1)],
            moves);
        Assert.Equal((3, 0), (board.EmptyRow, board.EmptyCol));
    }

    [Fact]
    public void Moving_distant_tile_in_same_column_slides_whole_segment()
    {
        var board = new Board(4);

        var moves = board.Move(0, 3);

        Assert.Equal(3, moves.Count);
        Assert.Equal(12, board[3, 3]);
        Assert.Equal(8, board[2, 3]);
        Assert.Equal(4, board[1, 3]);
        Assert.Equal(0, board[0, 3]);
    }

    [Theory]
    [InlineData(0, 0)] // diagonal
    [InlineData(1, 1)] // diagonal
    [InlineData(2, 2)] // the empty cell itself
    [InlineData(-1, 2)] // out of bounds
    [InlineData(2, 3)] // out of bounds
    public void Illegal_moves_do_nothing(int row, int col)
    {
        var board = new Board(3);

        var moves = board.Move(row, col);

        Assert.Empty(moves);
        Assert.True(board.IsSolved);
    }

    [Fact]
    public void Moving_back_restores_solved_state()
    {
        var board = new Board(4);

        board.Move(3, 0);
        board.Move(3, 3);

        Assert.True(board.IsSolved);
    }

    [Theory]
    [InlineData(3)]
    [InlineData(4)]
    [InlineData(5)]
    public void Shuffle_keeps_every_tile_and_is_not_solved(int size)
    {
        var board = new Board(size);

        board.Shuffle(new Random(42));

        Assert.False(board.IsSolved);
        var tiles = Enumerable.Range(0, size * size).Select(i => board[i / size, i % size]).Order();
        Assert.Equal(Enumerable.Range(0, size * size), tiles);
        Assert.Equal(0, board[board.EmptyRow, board.EmptyCol]);
    }

    [Theory]
    [InlineData(1)]
    [InlineData(7)]
    [InlineData(123)]
    public void Shuffled_board_is_solvable(int seed)
    {
        var board = new Board(4);
        board.Shuffle(new Random(seed));

        Assert.True(IsSolvable(board));
    }

    [Fact]
    public void Find_returns_tile_position()
    {
        var board = new Board(3);
        board.Move(2, 0);

        Assert.Equal((2, 1), board.Find(7));
        Assert.Equal((2, 0), board.Find(0));
    }

    /// <summary>Standard parity check for the n-puzzle.</summary>
    private static bool IsSolvable(Board board)
    {
        int n = board.Size;
        var tiles = new List<int>();
        for (int r = 0; r < n; r++)
            for (int c = 0; c < n; c++)
                if (board[r, c] != 0)
                    tiles.Add(board[r, c]);

        int inversions = 0;
        for (int i = 0; i < tiles.Count; i++)
            for (int j = i + 1; j < tiles.Count; j++)
                if (tiles[i] > tiles[j])
                    inversions++;

        if (n % 2 == 1)
            return inversions % 2 == 0;

        int emptyRowFromBottom = n - board.EmptyRow;
        return (inversions + emptyRowFromBottom) % 2 == 1;
    }
}
