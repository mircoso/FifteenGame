using Plugin.MauiMtAdmob;

namespace Fifteengame.Services;

/// <summary>Interstitials through Plugin.MauiMTAdmob; does nothing on unsupported platforms.</summary>
public sealed class AdMobService : IAdService
{
    private int _gamesSinceLastAd;

    public AdMobService()
    {
        if (!CrossMauiMTAdmob.IsSupported)
            return;

        // Preload the next interstitial every time one is closed.
        CrossMauiMTAdmob.Current.OnInterstitialClosed += (_, _) => LoadInterstitial();
        LoadInterstitial();
    }

    public void OnGameStarted()
    {
        if (!CrossMauiMTAdmob.IsSupported)
            return;

        _gamesSinceLastAd++;
        if (_gamesSinceLastAd < AdConfig.GamesPerInterstitial)
            return;

        if (CrossMauiMTAdmob.Current.IsInterstitialLoaded())
        {
            _gamesSinceLastAd = 0;
            CrossMauiMTAdmob.Current.ShowInterstitial();
        }
        else
        {
            LoadInterstitial();
        }
    }

    private static void LoadInterstitial()
    {
        if (!CrossMauiMTAdmob.Current.IsInterstitialLoaded())
            CrossMauiMTAdmob.Current.LoadInterstitial(AdConfig.InterstitialId);
    }
}
