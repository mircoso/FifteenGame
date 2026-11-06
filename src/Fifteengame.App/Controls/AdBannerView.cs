using Fifteengame.Services;
using Plugin.MauiMtAdmob;
using Plugin.MauiMtAdmob.Controls;
using Plugin.MauiMtAdmob.Extra;

namespace Fifteengame.Controls;

/// <summary>Adaptive AdMob banner; collapses to nothing where ads are not supported.</summary>
public sealed class AdBannerView : ContentView
{
    public AdBannerView()
    {
        if (!CrossMauiMTAdmob.IsSupported)
        {
            IsVisible = false;
            return;
        }

        Content = new MTAdView
        {
            AdsId = AdConfig.BannerId,
            AdSize = BannerSize.AnchoredAdaptive,
        };
    }
}
