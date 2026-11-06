using Foundation;
using Plugin.MauiMtAdmob;
using UIKit;

namespace Fifteengame;

[Register("AppDelegate")]
public class AppDelegate : MauiUIApplicationDelegate
{
    protected override MauiApp CreateMauiApp() => MauiProgram.CreateMauiApp();

    public override bool FinishedLaunching(UIApplication application, NSDictionary launchOptions)
    {
        bool result = base.FinishedLaunching(application, launchOptions);

        // The AdMob application id is read from GADApplicationIdentifier in Info.plist.
        CrossMauiMTAdmob.Current.Init();
        return result;
    }
}
