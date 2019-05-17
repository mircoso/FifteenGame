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

        async void OnNextPageButtonClicked(object sender, EventArgs e)
        {
            // Page appearance not animated
            //await Navigation.PushAsync(new PlayView());
        }

        void OnStartButtonClicked(object sender, EventArgs args)
        {
             DependencyService.Get<IAdInterstitial>().ShowAd();
            //NavigationPage.(new MainPage());
        }
    }
}