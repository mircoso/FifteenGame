namespace Fifteengame.Core;

/// <summary>Game difficulty. The numeric value is the persisted setting.</summary>
public enum Difficulty
{
    Easy = 0,
    Medium = 1,
    Hard = 2,
}

public static class DifficultyExtensions
{
    public const Difficulty Default = Difficulty.Medium;

    /// <summary>Number of tiles per side of the board.</summary>
    public static int BoardSize(this Difficulty difficulty) => difficulty switch
    {
        Difficulty.Easy => 3,
        Difficulty.Medium => 4,
        Difficulty.Hard => 5,
        _ => throw new ArgumentOutOfRangeException(nameof(difficulty), difficulty, null),
    };

    public static string DisplayName(this Difficulty difficulty) => difficulty switch
    {
        Difficulty.Easy => "Easy (3×3)",
        Difficulty.Medium => "Medium (4×4)",
        Difficulty.Hard => "Hard (5×5)",
        _ => difficulty.ToString(),
    };
}
