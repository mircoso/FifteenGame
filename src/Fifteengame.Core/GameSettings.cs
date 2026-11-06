namespace Fifteengame.Core;

/// <summary>User settings backed by <see cref="IKeyValueStore"/>.</summary>
public sealed class GameSettings(IKeyValueStore store)
{
    private const string LevelKey = "level";

    public Difficulty Difficulty
    {
        get => int.TryParse(store.Get(LevelKey), out int value) && Enum.IsDefined(typeof(Difficulty), value)
            ? (Difficulty)value
            : DifficultyExtensions.Default;
        set => store.Set(LevelKey, ((int)value).ToString());
    }
}
