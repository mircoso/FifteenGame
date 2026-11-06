namespace Fifteengame.Views;

public partial class AboutPage : ContentPage
{
    public AboutPage(IAppInfo appInfo)
    {
        InitializeComponent();
        versionLabel.Text = $"Version {appInfo.VersionString} ({appInfo.BuildString})";
    }
}
