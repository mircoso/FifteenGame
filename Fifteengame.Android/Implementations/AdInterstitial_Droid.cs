using System;
using Android.Gms.Ads;
using Fifteengame.Droid.DependencyServices;
using Xamarin.Forms;

[assembly: Dependency(typeof(AdInterstitial_Droid))]
namespace Fifteengame.Droid.DependencyServices
{
    public class AdInterstitial_Droid : IAdInterstitial
    {
        readonly InterstitialAd _interstitialAd;

        public AdInterstitial_Droid()
        {
            _interstitialAd = new InterstitialAd(Android.App.Application.Context)
            {
                AdUnitId = AppConstants.InterstitialAdId
            };
            LoadAd();
        }

        void LoadAd()
        {
            var requestbuilder = new AdRequest.Builder();
            //requestbuilder.AddTestDevice("7C6065FFD9479FC78EDC7CD2E55561F8");
            //requestbuilder.AddTestDevice("A227FC67676645C5065200441BD69135"); //Elena
            //B5466DC44BAA086BCAA40DF20686E8B2 //ìIvan
            _interstitialAd.LoadAd(requestbuilder.Build());
        }

        public void ShowAd()
        {
            if (_interstitialAd.IsLoaded)
                _interstitialAd.Show();

            LoadAd();
        }
    }
}