using Fifteengame.ViewModels;

namespace Fifteengame.Views;

public partial class HighScoresPage : ContentPage
{
    private readonly HighScoresViewModel _viewModel;

    public HighScoresPage(HighScoresViewModel viewModel)
    {
        InitializeComponent();
        BindingContext = _viewModel = viewModel;
    }

    protected override void OnAppearing()
    {
        base.OnAppearing();
        _viewModel.Load();
    }
}
