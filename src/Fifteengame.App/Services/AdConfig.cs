namespace Fifteengame.Services;

/// <summary>
/// AdMob identifiers. Debug builds always use Google's public test ad units
/// (https://developers.google.com/admob/android/test-ads): clicking real ads
/// during development can get the AdMob account suspended.
/// The application ids must also be set in AndroidManifest.xml and Info.plist.
/// </summary>
public static class AdConfig
{
    public const string AndroidAppId = "ca-app-pub-5549664777890806~1359175053";
    public const string IosAppId = "ca-app-pub-5549664777890806~9821308370";

    /// <summary>Show an interstitial at most once every this many games.</summary>
    public const int GamesPerInterstitial = 3;

    public static string BannerId => DeviceInfo.Platform == DevicePlatform.Android
#if DEBUG
        ? "ca-app-pub-3940256099942544/9214589741"
        : "ca-app-pub-3940256099942544/2435281174";
#else
        ? "ca-app-pub-5549664777890806/6912197713"
        : "ca-app-pub-5549664777890806/5793244089";
#endif

    public static string InterstitialId => DeviceInfo.Platform == DevicePlatform.Android
#if DEBUG
        ? "ca-app-pub-3940256099942544/1033173712"
        : "ca-app-pub-3940256099942544/4411468910";
#else
        ? "ca-app-pub-5549664777890806/5106848372"
        : "ca-app-pub-5549664777890806/6093940064";
#endif
}
