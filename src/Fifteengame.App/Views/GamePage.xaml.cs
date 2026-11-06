using Fifteengame.Core;
using Fifteengame.ViewModels;

namespace Fifteengame.Views;

public partial class GamePage : ContentPage
{
    private const uint SlideMilliseconds = 90;

    private readonly GameViewModel _viewModel;
    private readonly Dictionary<int, View> _tileViews = [];
    private readonly IDispatcherTimer _timer;
    private double _tileSize;
    private bool _isAnimating;

    public GamePage(GameViewModel viewModel)
    {
        InitializeComponent();
        BindingContext = _viewModel = viewModel;

        _timer = Dispatcher.CreateTimer();
        _timer.Interval = TimeSpan.FromSeconds(1);
        _timer.Tick += (_, _) => _viewModel.Tick();

        BuildTiles();
    }

    protected override void OnAppearing()
    {
        base.OnAppearing();
        _viewModel.BoardReset += OnBoardReset;
        _viewModel.GameWon += OnGameWon;
        _viewModel.Prepare();
        _timer.Start();
    }

    protected override void OnDisappearing()
    {
        _timer.Stop();
        _viewModel.BoardReset -= OnBoardReset;
        _viewModel.GameWon -= OnGameWon;
        base.OnDisappearing();
    }

    private Board Board => _viewModel.Session.Board;

    private void BuildTiles()
    {
        board.Children.Clear();
        _tileViews.Clear();

        int count = Board.Size * Board.Size - 1;
        for (int tile = 1; tile <= count; tile++)
        {
            var view = new Border
            {
                Padding = 1,
                StrokeThickness = 0,
                Content = new Image { Source = $"tile_{tile}.png", Aspect = Aspect.AspectFit },
                AutomationId = $"Tile{tile}",
            };

            int number = tile;
            var tap = new TapGestureRecognizer();
            tap.Tapped += (_, _) => OnTileTapped(number);
            view.GestureRecognizers.Add(tap);

            _tileViews[tile] = view;
            board.Children.Add(view);
        }

        LayoutTiles();
    }

    private void OnBoardReset(object? sender, EventArgs e)
    {
        if (_tileViews.Count != Board.Size * Board.Size - 1)
        {
            BuildTiles();
            UpdateBoardSize(boardHost.Width, boardHost.Height);
        }
        else
        {
            LayoutTiles();
        }
    }

    private void OnBoardHostSizeChanged(object? sender, EventArgs e) =>
        UpdateBoardSize(boardHost.Width, boardHost.Height);

    private void UpdateBoardSize(double width, double height)
    {
        if (width <= 0 || height <= 0)
            return;

        _tileSize = Math.Floor(Math.Min(width, height) / Board.Size);
        board.WidthRequest = board.HeightRequest = _tileSize * Board.Size;
        LayoutTiles();
    }

    private void LayoutTiles()
    {
        foreach (var (tile, view) in _tileViews)
        {
            var (row, col) = Board.Find(tile);
            view.TranslationX = view.TranslationY = 0;
            AbsoluteLayout.SetLayoutBounds(view, CellBounds(row, col));
        }
    }

    private Rect CellBounds(int row, int col) => new(col * _tileSize, row * _tileSize, _tileSize, _tileSize);

    private async void OnTileTapped(int tile)
    {
        if (_isAnimating)
            return;

        var (row, col) = Board.Find(tile);
        var moves = _viewModel.Tap(row, col);
        if (moves.Count == 0)
            return;

        _isAnimating = true;
        try
        {
            // All tiles of a segment slide together, by one cell.
            await Task.WhenAll(moves.Select(SlideAsync));
        }
        finally
        {
            _isAnimating = false;
        }
    }

    private async Task SlideAsync(TileMove move)
    {
        var view = _tileViews[move.Tile];
        double dx = (move.ToCol - move.FromCol) * _tileSize;
        double dy = (move.ToRow - move.FromRow) * _tileSize;

        await view.TranslateToAsync(dx, dy, SlideMilliseconds, Easing.CubicOut);

        AbsoluteLayout.SetLayoutBounds(view, CellBounds(move.ToRow, move.ToCol));
        view.TranslationX = view.TranslationY = 0;
    }

    private async void OnGameWon(object? sender, GameWonEventArgs e)
    {
        string rank = e.Rank is { } r ? $"\nNew high score: #{r}!" : string.Empty;
        string title = $"Solved in {GameViewModel.Format(e.Score.Time)} with {e.Score.Moves} moves.{rank}";

        // Let the last slide finish before the sheet covers the board.
        await Task.Delay((int)SlideMilliseconds + 50);

        string action = await DisplayActionSheetAsync(title, null, null, "New game", "Hit score", "Menu");
        switch (action)
        {
            case "New game":
                _viewModel.StartCommand.Execute(null);
                break;
            case "Hit score":
                await Shell.Current.GoToAsync(Routes.HighScores);
                break;
            case "Menu":
                await Shell.Current.GoToAsync("..");
                break;
        }
    }
}
