namespace Fifteengame.Core;

public enum GameState
{
    /// <summary>Board shown in solved order, waiting for "Start".</summary>
    Ready,
    Playing,
    Won,
}

/// <summary>One game: board, move counter and clock. Time comes from <see cref="TimeProvider"/> so it is testable.</summary>
public sealed class GameSession
{
    private readonly TimeProvider _time;
    private readonly Random _random;
    private long _startTimestamp;
    private TimeSpan _finalTime;

    public GameSession(Difficulty difficulty, TimeProvider? time = null, Random? random = null)
    {
        Difficulty = difficulty;
        Board = new Board(difficulty.BoardSize());
        _time = time ?? TimeProvider.System;
        _random = random ?? Random.Shared;
    }

    public Difficulty Difficulty { get; }

    public Board Board { get; }

    public GameState State { get; private set; } = GameState.Ready;

    public int Moves { get; private set; }

    public TimeSpan Elapsed => State switch
    {
        GameState.Playing => _time.GetElapsedTime(_startTimestamp),
        GameState.Won => _finalTime,
        _ => TimeSpan.Zero,
    };

    /// <summary>Shuffles the board and starts the clock.</summary>
    public void Start()
    {
        Board.Reset();
        Board.Shuffle(_random);
        Moves = 0;
        _finalTime = TimeSpan.Zero;
        _startTimestamp = _time.GetTimestamp();
        State = GameState.Playing;
    }

    /// <summary>Plays a tap. Ignored unless a game is in progress.</summary>
    public IReadOnlyList<TileMove> Tap(int row, int col)
    {
        if (State != GameState.Playing)
            return [];

        var moves = Board.Move(row, col);
        if (moves.Count == 0)
            return moves;

        Moves += moves.Count;

        if (Board.IsSolved)
        {
            _finalTime = _time.GetElapsedTime(_startTimestamp);
            State = GameState.Won;
        }

        return moves;
    }

    public HighScore ToHighScore() =>
        State == GameState.Won
            ? new HighScore(Difficulty, Moves, _finalTime, _time.GetUtcNow())
            : throw new InvalidOperationException("The game has not been won yet.");
}
