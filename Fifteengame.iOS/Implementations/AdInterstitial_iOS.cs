using System;
using Fifteengame.iOS;
using Google.MobileAds;    
using UIKit;    
using Xamarin.Forms;

[assembly: Dependency(typeof(AdInterstitial_iOS))]    
namespace Fifteengame.iOS
{
    public class AdInterstitial_iOS : IAdInterstitial
    {
        Interstitial interstitial;

        public AdInterstitial_iOS()
        {
            LoadAd();
            interstitial.ScreenDismissed += (s, e) => LoadAd();
        }

        void LoadAd()
        { 
            interstitial = new Interstitial(AppConstants.InterstitialAdId);

            var request = Request.GetDefaultRequest();
            //request.TestDevices = new string[] { "29fd4f531bbf06d378fb29a9690c83f1", "GADSimulator" };
            interstitial.LoadRequest(request);
        }

        public void ShowAd()
        {
            if (interstitial.IsReady)
            {
                var viewController = GetVisibleViewController();
                interstitial.PresentFromRootViewController(viewController);
            }
        }
        UIViewController GetVisibleViewController()
        {
            var rootController = UIApplication.SharedApplication.KeyWindow.RootViewController;

            if (rootController.PresentedViewController == null)
                return rootController;

            if (rootController.PresentedViewController is UINavigationController)
            {
                return ((UINavigationController)rootController.PresentedViewController).VisibleViewController;
            }

            if (rootController.PresentedViewController is UITabBarController)
            {
                return ((UITabBarController)rootController.PresentedViewController).SelectedViewController;
            }

            return rootController.PresentedViewController;
        }
    }
}