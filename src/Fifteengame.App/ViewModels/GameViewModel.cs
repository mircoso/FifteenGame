using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using Fifteengame.Core;
using Fifteengame.Services;

namespace Fifteengame.ViewModels;

public sealed class GameWonEventArgs(HighScore score, int? rank) : EventArgs
{
    public HighScore Score { get; } = score;

    /// <summary>1-based position in the high-score table, null when it did not make it.</summary>
    public int? Rank { get; } = rank;
}

public partial class GameViewModel(GameSettings settings, HighScoreService highScores, IAdService ads) : ObservableObject
{
    public GameSession Session { get; private set; } = new(settings.Difficulty);

    [ObservableProperty]
    public partial string ElapsedText { get; set; } = Format(TimeSpan.Zero);

    [ObservableProperty]
    public partial int Moves { get; set; }

    [ObservableProperty]
    [NotifyPropertyChangedFor(nameof(StartButtonText))]
    public partial bool IsPlaying { get; set; }

    public string StartButtonText => IsPlaying ? "Restart" : "Start";

    public string DifficultyText => Session.Difficulty.DisplayName();

    /// <summary>The whole board must be laid out again (new session or shuffle).</summary>
    public event EventHandler? BoardReset;

    public event EventHandler<GameWonEventArgs>? GameWon;

    /// <summary>Called when the page appears: picks up a difficulty changed in Settings.</summary>
    public void Prepare()
    {
        if (Session.Difficulty == settings.Difficulty)
            return;

        Session = new GameSession(settings.Difficulty);
        IsPlaying = false;
        Moves = 0;
        ElapsedText = Format(TimeSpan.Zero);
        OnPropertyChanged(nameof(DifficultyText));
        BoardReset?.Invoke(this, EventArgs.Empty);
    }

    [RelayCommand]
    private void Start()
    {
        ads.OnGameStarted();

        Session.Start();
        IsPlaying = true;
        Moves = 0;
        ElapsedText = Format(TimeSpan.Zero);
        BoardReset?.Invoke(this, EventArgs.Empty);
    }

    public IReadOnlyList<TileMove> Tap(int row, int col)
    {
        var moves = Session.Tap(row, col);
        if (moves.Count == 0)
            return moves;

        Moves = Session.Moves;

        if (Session.State == GameState.Won)
        {
            IsPlaying = false;
            ElapsedText = Format(Session.Elapsed);

            var score = Session.ToHighScore();
            int? rank = highScores.Add(score);
            GameWon?.Invoke(this, new GameWonEventArgs(score, rank));
        }

        return moves;
    }

    /// <summary>Called once a second by the page timer.</summary>
    public void Tick()
    {
        if (IsPlaying)
            ElapsedText = Format(Session.Elapsed);
    }

    public static string Format(TimeSpan time) =>
        time.TotalHours >= 1 ? time.ToString(@"h\:mm\:ss") : time.ToString(@"mm\:ss");
}
