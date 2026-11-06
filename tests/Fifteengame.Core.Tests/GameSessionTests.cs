using Fifteengame.Core;

namespace Fifteengame.Core.Tests;

public class GameSessionTests
{
    [Fact]
    public void Taps_are_ignored_before_start()
    {
        var session = new GameSession(Difficulty.Easy, new ManualTimeProvider());

        Assert.Empty(session.Tap(2, 1));
        Assert.Equal(GameState.Ready, session.State);
        Assert.Equal(TimeSpan.Zero, session.Elapsed);
    }

    [Fact]
    public void Start_shuffles_and_starts_clock()
    {
        var time = new ManualTimeProvider();
        var session = new GameSession(Difficulty.Medium, time, new Random(1));

        session.Start();
        time.Advance(TimeSpan.FromSeconds(12));

        Assert.Equal(GameState.Playing, session.State);
        Assert.False(session.Board.IsSolved);
        Assert.Equal(TimeSpan.FromSeconds(12), session.Elapsed);
        Assert.Equal(0, session.Moves);
    }

    [Fact]
    public void Solving_the_board_wins_and_freezes_the_clock()
    {
        var time = new ManualTimeProvider();
        var session = new GameSession(Difficulty.Easy, time, new Random(3));
        session.Start();

        time.Advance(TimeSpan.FromSeconds(30));
        SolveByReplayingSolution(session);
        time.Advance(TimeSpan.FromSeconds(100));

        Assert.Equal(GameState.Won, session.State);
        Assert.True(session.Board.IsSolved);
        Assert.Equal(TimeSpan.FromSeconds(30), session.Elapsed);
        Assert.True(session.Moves > 0);

        var score = session.ToHighScore();
        Assert.Equal(Difficulty.Easy, score.Difficulty);
        Assert.Equal(session.Moves, score.Moves);
        Assert.Equal(TimeSpan.FromSeconds(30), score.Time);
    }

    [Fact]
    public void Moves_count_every_tile_that_slid()
    {
        var session = new GameSession(Difficulty.Medium, new ManualTimeProvider(), new Random(5));
        session.Start();
        var board = session.Board;

        // Tap the far end of the empty cell's row: slides every tile in between.
        int farCol = board.EmptyCol == 0 ? board.Size - 1 : 0;
        int expected = Math.Abs(farCol - board.EmptyCol);

        session.Tap(board.EmptyRow, farCol);

        Assert.Equal(expected, session.Moves);
    }

    [Fact]
    public void ToHighScore_requires_a_won_game()
    {
        var session = new GameSession(Difficulty.Easy, new ManualTimeProvider());

        Assert.Throws<InvalidOperationException>(session.ToHighScore);
    }

    /// <summary>Breadth-first search; fine for a 3×3 board.</summary>
    private static void SolveByReplayingSolution(GameSession session)
    {
        var board = session.Board;
        int n = board.Size;
        string Encode(int[] cells) => string.Join(",", cells);

        int[] start = Enumerable.Range(0, n * n).Select(i => board[i / n, i % n]).ToArray();
        string goal = Encode([.. Enumerable.Range(1, n * n - 1), 0]);

        var previous = new Dictionary<string, (string Parent, int Row, int Col)?> { [Encode(start)] = null };
        var queue = new Queue<int[]>([start]);
        string? found = null;

        while (queue.Count > 0 && found is null)
        {
            int[] cells = queue.Dequeue();
            int empty = Array.IndexOf(cells, 0);
            int er = empty / n, ec = empty % n;

            foreach (var (dr, dc) in new[] { (-1, 0), (1, 0), (0, -1), (0, 1) })
            {
                int r = er + dr, c = ec + dc;
                if (r < 0 || r >= n || c < 0 || c >= n)
                    continue;

                int[] next = (int[])cells.Clone();
                (next[empty], next[r * n + c]) = (next[r * n + c], 0);
                string key = Encode(next);
                if (previous.ContainsKey(key))
                    continue;

                previous[key] = (Encode(cells), r, c);
                if (key == goal)
                {
                    found = key;
                    break;
                }
                queue.Enqueue(next);
            }
        }

        Assert.NotNull(found);
        var path = new Stack<(int Row, int Col)>();
        for (var step = previous[found]; step is not null; step = previous[step.Value.Parent])
            path.Push((step.Value.Row, step.Value.Col));

        foreach (var (row, col) in path)
            Assert.NotEmpty(session.Tap(row, col));
    }
}
