using CommunityToolkit.Mvvm.ComponentModel;
using Fifteengame.Core;

namespace Fifteengame.ViewModels;

public sealed record DifficultyOption(Difficulty Value, string Name);

public partial class SettingsViewModel : ObservableObject
{
    private readonly GameSettings _settings;

    public SettingsViewModel(GameSettings settings)
    {
        _settings = settings;
        Difficulty = settings.Difficulty;
    }

    public IReadOnlyList<DifficultyOption> Options { get; } =
        Enum.GetValues<Difficulty>().Select(d => new DifficultyOption(d, d.DisplayName())).ToList();

    /// <summary>Bound to RadioButtonGroup.SelectedValue, which works with object.</summary>
    [ObservableProperty]
    public partial object Difficulty { get; set; }

    partial void OnDifficultyChanged(object value)
    {
        if (value is Difficulty difficulty)
            _settings.Difficulty = difficulty;
    }
}
