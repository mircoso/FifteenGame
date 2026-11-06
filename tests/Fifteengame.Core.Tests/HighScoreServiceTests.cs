using Fifteengame.Core;

namespace Fifteengame.Core.Tests;

public class HighScoreServiceTests
{
    private static readonly DateTimeOffset Now = new(2026, 11, 6, 12, 0, 0, TimeSpan.Zero);

    private static HighScore Score(int seconds, int moves = 50, Difficulty d = Difficulty.Medium) =>
        new(d, moves, TimeSpan.FromSeconds(seconds), Now);

    [Fact]
    public void Empty_store_has_no_scores()
    {
        var service = new HighScoreService(new InMemoryStore());

        Assert.Empty(service.GetAll());
    }

    [Fact]
    public void Scores_are_ranked_by_time_then_moves()
    {
        var service = new HighScoreService(new InMemoryStore());

        Assert.Equal(1, service.Add(Score(60)));
        Assert.Equal(1, service.Add(Score(30)));
        Assert.Equal(2, service.Add(Score(30, moves: 80)));

        Assert.Equal([30, 30, 60], service.Get(Difficulty.Medium).Select(s => (int)s.Time.TotalSeconds));
        Assert.Equal(50, service.Get(Difficulty.Medium)[0].Moves);
    }

    [Fact]
    public void Table_keeps_only_the_best_ten_per_difficulty()
    {
        var service = new HighScoreService(new InMemoryStore());
        for (int i = 1; i <= HighScoreService.MaxEntriesPerDifficulty; i++)
            service.Add(Score(i * 10));

        Assert.Null(service.Add(Score(999)));
        Assert.Equal(1, service.Add(Score(5)));

        var table = service.Get(Difficulty.Medium);
        Assert.Equal(HighScoreService.MaxEntriesPerDifficulty, table.Count);
        Assert.DoesNotContain(table, s => s.Time == TimeSpan.FromSeconds(100));
    }

    [Fact]
    public void Difficulties_have_separate_tables()
    {
        var service = new HighScoreService(new InMemoryStore());

        service.Add(Score(10, d: Difficulty.Easy));
        service.Add(Score(20, d: Difficulty.Hard));

        Assert.Single(service.Get(Difficulty.Easy));
        Assert.Single(service.Get(Difficulty.Hard));
        Assert.Empty(service.Get(Difficulty.Medium));
    }

    [Fact]
    public void Scores_survive_a_new_service_instance()
    {
        var store = new InMemoryStore();
        new HighScoreService(store).Add(Score(42));

        var score = Assert.Single(new HighScoreService(store).GetAll());
        Assert.Equal(Score(42), score);
    }

    [Fact]
    public void Corrupt_data_is_treated_as_empty()
    {
        var store = new InMemoryStore();
        store.Set("highscores", "{not json");

        var service = new HighScoreService(store);

        Assert.Empty(service.GetAll());
        Assert.Equal(1, service.Add(Score(10)));
    }

    [Fact]
    public void Clear_removes_everything()
    {
        var service = new HighScoreService(new InMemoryStore());
        service.Add(Score(10));

        service.Clear();

        Assert.Empty(service.GetAll());
    }
}

public class GameSettingsTests
{
    [Fact]
    public void Default_difficulty_is_medium()
    {
        Assert.Equal(Difficulty.Medium, new GameSettings(new InMemoryStore()).Difficulty);
    }

    [Theory]
    [InlineData("garbage")]
    [InlineData("7")]
    public void Invalid_stored_value_falls_back_to_default(string stored)
    {
        var store = new InMemoryStore();
        store.Set("level", stored);

        Assert.Equal(Difficulty.Medium, new GameSettings(store).Difficulty);
    }

    [Fact]
    public void Difficulty_is_persisted()
    {
        var store = new InMemoryStore();
        new GameSettings(store).Difficulty = Difficulty.Hard;

        Assert.Equal(Difficulty.Hard, new GameSettings(store).Difficulty);
    }
}
