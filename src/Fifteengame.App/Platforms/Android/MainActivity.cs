using Android.App;
using Android.Content.PM;
using Android.OS;
using Fifteengame.Services;
using Plugin.MauiMtAdmob;

namespace Fifteengame;

[Activity(
    Theme = "@style/Maui.SplashTheme",
    MainLauncher = true,
    LaunchMode = LaunchMode.SingleTop,
    ConfigurationChanges = ConfigChanges.ScreenSize | ConfigChanges.Orientation | ConfigChanges.UiMode |
                           ConfigChanges.ScreenLayout | ConfigChanges.SmallestScreenSize | ConfigChanges.Density)]
public class MainActivity : MauiAppCompatActivity
{
    protected override void OnCreate(Bundle? savedInstanceState)
    {
        base.OnCreate(savedInstanceState);

        // Initialises the Google Mobile Ads SDK in the background.
        CrossMauiMTAdmob.Current.Init(this, AdConfig.AndroidAppId);
    }
}
