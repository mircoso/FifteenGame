using System;
using Android.Gms.Ads;
using Xamarin.Forms;
using Xamarin.Forms.Platform.Android;
using Android.Content;
using Fifteengame;
using Fifteengame.Droid;
using Android.Widget;
using Fifteengame.Droid.CustomRenders;
/*
[assembly: ExportRenderer(typeof(AdBanner), typeof(Fifteengame.Droid.AdBanner_Droid))]
namespace Fifteengame.Droid
{
public class AdBanner_Droid : ViewRenderer<AdBanner, AdView>
{
string adUnitId = string.Empty;
//Note you may want to adjust this, see further down.
AdSize adSize = AdSize.SmartBanner;
AdView adView;
AdView CreateNativeAdControl()
{
if (adView != null)
return adView;

// This is a string in the Resources/values/strings.xml that I added or you can modify it here. This comes from admob and contains a / in it
adUnitId = Forms.Context.Resources.GetString(Resource.String.banner_ad_unit_id);
adView = new AdView(Forms.Context);
adView.AdSize = adSize;
adView.AdUnitId = adUnitId;

var adParams = new LinearLayout.LayoutParams(LayoutParams.WrapContent, LayoutParams.WrapContent);

adView.LayoutParameters = adParams;

adView.LoadAd(new AdRequest
.Builder()
.Build());
return adView;
}

protected override void OnElementChanged(ElementChangedEventArgs<Controls.AdControlView> e)
{
base.OnElementChanged(e);
if (Control == null)
{
CreateNativeAdControl();
SetNativeControl(adView);
}
}
}
}
*/

[assembly: ExportRenderer(typeof(AdBanner), typeof(AdBanner_Droid))]
namespace Fifteengame.Droid.CustomRenders
{
    public class AdBanner_Droid : ViewRenderer
    {
        Context context;
        public AdBanner_Droid(Context _context) : base(_context)
        {
            context = _context;
        }

        private int GetSmartBannerDpHeight()
        {
            var dpHeight = Resources.DisplayMetrics.HeightPixels / Resources.DisplayMetrics.Density;

            if (dpHeight <= 400) return 32;
            if (dpHeight > 400 && dpHeight <= 720) return 50;
            return 90;
        }

        protected override void OnElementChanged(ElementChangedEventArgs<View> e)
        {
            base.OnElementChanged(e);
            if (e.OldElement == null)
            {
                var adView = new AdView(Context);
                switch ((Element as AdBanner).Size)
                {
                    case AdBanner.Sizes.Standardbanner:
                        adView.AdSize = AdSize.Banner;
                        break;
                    case AdBanner.Sizes.LargeBanner:
                        adView.AdSize = AdSize.LargeBanner;
                        break;
                    case AdBanner.Sizes.MediumRectangle:
                        adView.AdSize = AdSize.MediumRectangle;
                        break;
                    case AdBanner.Sizes.FullBanner:
                        adView.AdSize = AdSize.FullBanner;
                        break;
                    case AdBanner.Sizes.Leaderboard:
                        adView.AdSize = AdSize.Leaderboard;
                        break;
                    case AdBanner.Sizes.SmartBannerPortrait:
                        adView.AdSize = AdSize.SmartBanner;
                        break;
                    default:
                        adView.AdSize = AdSize.Banner;
                        break;
                }
                adView.AdUnitId = AppConstants.BannerId;

                var requestbuilder = new AdRequest.Builder();
                //requestbuilder.AddTestDevice("7C6065FFD9479FC78EDC7CD2E55561F8");

#if !DEBUG
                adView.LoadAd(requestbuilder.Build());
                e.NewElement.HeightRequest = GetSmartBannerDpHeight();
#endif

                SetNativeControl(adView);

            }
        }
    }
}
