using System;
using System.ComponentModel;
using System.Threading.Tasks;
using Fifteengame.Views;
using Xamarin.Forms;

namespace Fifteengame
{
    // Learn more about making custom code visible in the Xamarin.Forms previewer
    // by visiting https://aka.ms/xamarinforms-previewer
    [DesignTimeVisible(true)]
    public partial class MainPage : ContentPage
    {
        public MainPage()
        {
            InitializeComponent();
        }

        void OnGameButtonClicked(object sender, EventArgs args)
        {
            DependencyService.Get<IAdInterstitial>().ShowAd();
            Navigation.PushAsync(new GamePage());
        }

        void OnSettingButtonClicked(object sender, EventArgs args)
        {
            Navigation.PushAsync(new SettingPage());
        }

        void OnHitScoreButtonClicked(object sender, EventArgs args)
        {
            Navigation.PushAsync(new HitScorePage());
        }

        void OnAboutButtonClicked(object sender, EventArgs args)
        {
            Navigation.PushAsync(new AboutPage());
        }
    }
}