using Xamarin.Forms;

namespace Fifteengame
{
    public class AdBanner : View
    {
        public AdBanner()
        {
            this.BackgroundColor = Color.White;  //Color.Accent;
        }

        public enum Sizes { Standardbanner, LargeBanner, MediumRectangle, FullBanner, Leaderboard, SmartBannerPortrait }

        public Sizes Size { get; set; }
    }
}