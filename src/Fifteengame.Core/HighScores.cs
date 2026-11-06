using System.Text.Json;

namespace Fifteengame.Core;

public sealed record HighScore(Difficulty Difficulty, int Moves, TimeSpan Time, DateTimeOffset Date);

/// <summary>Minimal key/value storage, implemented with MAUI Preferences in the app.</summary>
public interface IKeyValueStore
{
    string? Get(string key);

    void Set(string key, string value);
}

/// <summary>Keeps the best results per difficulty: fastest time first, fewer moves breaks ties.</summary>
public sealed class HighScoreService(IKeyValueStore store)
{
    public const int MaxEntriesPerDifficulty = 10;
    private const string Key = "highscores";

    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public IReadOnlyList<HighScore> GetAll() => Load();

    public IReadOnlyList<HighScore> Get(Difficulty difficulty) =>
        Load().Where(s => s.Difficulty == difficulty).ToList();

    /// <summary>Records a result and returns its 1-based rank, or null if it did not make the table.</summary>
    public int? Add(HighScore score)
    {
        var all = Load();
        var table = all.Where(s => s.Difficulty == score.Difficulty).Append(score).ToList();
        var ranked = Rank(table).Take(MaxEntriesPerDifficulty).ToList();

        int index = ranked.IndexOf(score);
        if (index < 0)
            return null;

        var others = all.Where(s => s.Difficulty != score.Difficulty);
        Save(others.Concat(ranked).ToList());
        return index + 1;
    }

    public void Clear() => store.Set(Key, "[]");

    private static IEnumerable<HighScore> Rank(IEnumerable<HighScore> scores) =>
        scores.OrderBy(s => s.Time).ThenBy(s => s.Moves).ThenBy(s => s.Date);

    private List<HighScore> Load()
    {
        string? json = store.Get(Key);
        if (string.IsNullOrWhiteSpace(json))
            return [];

        try
        {
            var scores = JsonSerializer.Deserialize<List<HighScore>>(json, JsonOptions) ?? [];
            return Rank(scores).ToList();
        }
        catch (JsonException)
        {
            // Corrupt data must never crash the app: start a fresh table.
            return [];
        }
    }

    private void Save(List<HighScore> scores) =>
        store.Set(Key, JsonSerializer.Serialize(scores, JsonOptions));
}
