using Fifteengame.Views;

namespace Fifteengame;

public static class Routes
{
    public const string Game = "game";
    public const string Settings = "settings";
    public const string HighScores = "highscores";
    public const string About = "about";
}

public partial class AppShell : Shell
{
    public AppShell()
    {
        InitializeComponent();

        // Pages are resolved from the DI container (registered in MauiProgram).
        Routing.RegisterRoute(Routes.Game, typeof(GamePage));
        Routing.RegisterRoute(Routes.Settings, typeof(SettingsPage));
        Routing.RegisterRoute(Routes.HighScores, typeof(HighScoresPage));
        Routing.RegisterRoute(Routes.About, typeof(AboutPage));
    }
}
