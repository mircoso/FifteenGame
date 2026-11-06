using Fifteengame.Core;
using Fifteengame.Services;
using Fifteengame.ViewModels;
using Fifteengame.Views;
using Microsoft.Extensions.Logging;
using Plugin.MauiMtAdmob;

namespace Fifteengame;

public static class MauiProgram
{
    public static MauiApp CreateMauiApp()
    {
        var builder = MauiApp.CreateBuilder();
        builder
            .UseMauiApp<App>()
            .UseMauiMTAdmob();

#if DEBUG
        builder.Logging.AddDebug();
#endif

        var services = builder.Services;

        // Platform services
        services.AddSingleton(Preferences.Default);
        services.AddSingleton(AppInfo.Current);

        // Domain
        services.AddSingleton<IKeyValueStore, PreferencesStore>();
        services.AddSingleton<GameSettings>();
        services.AddSingleton<HighScoreService>();
        services.AddSingleton<IAdService, AdMobService>();

        // Pages and view models (a fresh instance per navigation)
        services.AddTransient<MainPage>();
        services.AddTransient<GamePage>();
        services.AddTransient<GameViewModel>();
        services.AddTransient<SettingsPage>();
        services.AddTransient<SettingsViewModel>();
        services.AddTransient<HighScoresPage>();
        services.AddTransient<HighScoresViewModel>();
        services.AddTransient<AboutPage>();

        return builder.Build();
    }
}
