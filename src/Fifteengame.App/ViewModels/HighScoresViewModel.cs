using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using Fifteengame.Core;

namespace Fifteengame.ViewModels;

public sealed record HighScoreRow(int Rank, string Time, int Moves, string Date);

public partial class HighScoresViewModel(HighScoreService highScores, GameSettings settings) : ObservableObject
{
    public IReadOnlyList<string> DifficultyNames { get; } =
        Enum.GetValues<Difficulty>().Select(d => d.DisplayName()).ToList();

    public ObservableCollection<HighScoreRow> Rows { get; } = [];

    /// <summary>Index into <see cref="DifficultyNames"/>, equal to the <see cref="Core.Difficulty"/> value.</summary>
    [ObservableProperty]
    public partial int SelectedIndex { get; set; } = (int)settings.Difficulty;

    [ObservableProperty]
    public partial bool IsEmpty { get; set; } = true;

    partial void OnSelectedIndexChanged(int value) => Load();

    public void Load()
    {
        Rows.Clear();
        if (SelectedIndex < 0)
            return;

        int rank = 1;
        foreach (var score in highScores.Get((Difficulty)SelectedIndex))
        {
            Rows.Add(new HighScoreRow(
                rank++,
                GameViewModel.Format(score.Time),
                score.Moves,
                score.Date.ToLocalTime().ToString("d")));
        }
        IsEmpty = Rows.Count == 0;
    }

    [RelayCommand]
    private async Task ClearAsync()
    {
        if (Shell.Current is { } shell &&
            !await shell.DisplayAlertAsync("Hit score", "Delete all scores?", "Delete", "Cancel"))
        {
            return;
        }

        highScores.Clear();
        Load();
    }
}
