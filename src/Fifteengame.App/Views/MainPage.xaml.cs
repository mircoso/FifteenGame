namespace Fifteengame.Views;

public partial class MainPage : ContentPage
{
    public MainPage()
    {
        InitializeComponent();
    }

    private async void OnGameClicked(object? sender, EventArgs e) => await Shell.Current.GoToAsync(Routes.Game);

    private async void OnSettingsClicked(object? sender, EventArgs e) => await Shell.Current.GoToAsync(Routes.Settings);

    private async void OnHighScoresClicked(object? sender, EventArgs e) => await Shell.Current.GoToAsync(Routes.HighScores);

    private async void OnAboutClicked(object? sender, EventArgs e) => await Shell.Current.GoToAsync(Routes.About);
}
