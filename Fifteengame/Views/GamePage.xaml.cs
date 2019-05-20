using System;
using System.Threading.Tasks;
using Xamarin.Forms;

namespace Fifteengame.Views
{
    public partial class GamePage : ContentPage
    {
        private int emptyCol = 0;

        // Empty row and column
        private int emptyRow = 0;

        private bool isBusy;

        // Number of tiles horizontally and vertically,
        //  fixed based on available bitmaps
        private int NUM = 4;

        // Array of tiles
        private Tile[,] tiles = new Tile[4, 4];

        private double tileSize;

        private DateTime startGame;
        private int score = 0;
        private bool startPlayGame = false;

        public GamePage()
        {
            InitializeComponent();

            int setting = 1;

            if (Application.Current.Properties.ContainsKey("level") &&
                !string.IsNullOrEmpty(Application.Current.Properties["level"]?.ToString()))
            {
                setting = int.Parse(Application.Current.Properties["level"]?.ToString());
            }
            switch (setting)
            {
                case 1:
                    NUM = 4;
                    break;

                case 2:
                    NUM = 5;
                    break;

                case 0:
                default:
                    NUM = 3;
                    break;
            }

            // Empty row and column
            emptyRow = NUM - 1;
            emptyCol = NUM - 1;

            tiles = new Tile[NUM, NUM];

            int c = 1;
            // Loop through the rows and columns.
            for (int row = 0; row < NUM; row++)
            {
                for (int col = 0; col < NUM; col++)
                {
                    // But skip the last one!
                    if (row == NUM - 1 && col == NUM - 1)
                        break;

                    // Create the tile
                    Tile tile = new Tile(row, col, c++);

                    // Add tap recognition.
                    TapGestureRecognizer tapGestureRecognizer = new TapGestureRecognizer();
                    tapGestureRecognizer.Tapped += OnTileTapped;
                    tile.TileView.GestureRecognizers.Add(tapGestureRecognizer);

                    // Add the tile to the array and the AbsoluteLayout.
                    tiles[row, col] = tile;
                    absoluteLayout.Children.Add(tile.TileView);
                }
            }
        }

        private async Task AnimateTile(int row, int col, int newRow, int newCol, uint length)
        {
            // The tile to be animated.
            Tile tile = tiles[row, col];
            View tileView = tile.TileView;

            // The destination rectangle.
            Rectangle rect = new Rectangle(emptyCol * tileSize,
                                           emptyRow * tileSize,
                                           tileSize,
                                           tileSize);

            // Animate it!
            await tileView.LayoutTo(rect, length);

            // Set layout bounds to same Rectangle.
            AbsoluteLayout.SetLayoutBounds(tileView, rect);

            // Set several variables and properties for new layout.
            tiles[newRow, newCol] = tile;
            tile.Row = newRow;
            tile.Col = newCol;
            tiles[row, col] = null;
            emptyRow = row;
            emptyCol = col;
        }

        private void OnContainerSizeChanged(object sender, EventArgs args)
        {
            View container = (View)sender;
            double width = container.Width;
            double height = container.Height;

            if (width <= 0 || height <= 0)
                return;

            // Orient StackLayout based on portrait/landscape mode.
            stackLayout.Orientation = (width < height) ? StackOrientation.Vertical :
                                                         StackOrientation.Horizontal;

            // Calculate tile size and position based on ContentView size.
            tileSize = Math.Min(width, height) / NUM;
            absoluteLayout.WidthRequest = NUM * tileSize;
            absoluteLayout.HeightRequest = NUM * tileSize;

            foreach (View fileView in absoluteLayout.Children)
            {
                Tile tile = Tile.Dictionary[fileView];

                // Set tile bounds.
                AbsoluteLayout.SetLayoutBounds(fileView, new Rectangle(tile.Col * tileSize,
                                                                       tile.Row * tileSize,
                                                                       tileSize,
                                                                       tileSize));
            }
        }

        private async void OnRandomizeButtonClicked(object sender, EventArgs args)
        {
            Button button = (Button)sender;
            button.IsEnabled = false;
            Random rand = new Random();

            isBusy = true;

            // Simulate some fast crazy taps.
            for (int i = 0; i < 20; i++)
            {
                await ShiftIntoEmpty(rand.Next(NUM), emptyCol, 5);
                await ShiftIntoEmpty(emptyRow, rand.Next(NUM), 5);
            }
            button.IsEnabled = true;

            startGame = DateTime.Now;
            score = 0;
            startPlayGame = true;

            Device.StartTimer(TimeSpan.FromSeconds(1), () => {
                lblTimer.Text = $"{DateTime.Now.Subtract(startGame).Duration().ToString()}";
                score--;
                return startPlayGame;
            });

            isBusy = false;
        }

        private async void OnTileTapped(object sender, EventArgs args)
        {
            if (isBusy)
                return;

            isBusy = true;

            View tileView = (View)sender;
            Tile tappedTile = Tile.Dictionary[tileView];

            await ShiftIntoEmpty(tappedTile.Row, tappedTile.Col);

            //Control result
            startPlayGame = false;

            string action = await DisplayActionSheet("Game Completed,", "New Game", "Menu", "Setting", "Hit score", "About");

            //Toast.MakeText(ApplicationContext, message, ToastLength.Long).Show();

            switch (action)
            {
                case "New Game":
                    OnRandomizeButtonClicked(null, null);
                    break;
                case "Menu":
                    await Navigation.PopAsync();
                    break;
                case "Setting":
                    await Navigation.PushAsync(new SettingPage());
                    break;
                case "Hit score":
                    await Navigation.PushAsync(new HitScorePage());
                    break;
                case "About":
                    await Navigation.PushAsync(new AboutPage());
                    break;
            }

            isBusy = false;
        }

        private async Task ShiftIntoEmpty(int tappedRow, int tappedCol, uint length = 100)
        {
            // Shift columns.
            if (tappedRow == emptyRow && tappedCol != emptyCol)
            {
                int inc = Math.Sign(tappedCol - emptyCol);
                int begCol = emptyCol + inc;
                int endCol = tappedCol + inc;

                for (int col = begCol; col != endCol; col += inc)
                {
                    await AnimateTile(emptyRow, col, emptyRow, emptyCol, length);
                }
            }
            // Shift rows.
            else if (tappedCol == emptyCol && tappedRow != emptyRow)
            {
                int inc = Math.Sign(tappedRow - emptyRow);
                int begRow = emptyRow + inc;
                int endRow = tappedRow + inc;

                for (int row = begRow; row != endRow; row += inc)
                {
                    await AnimateTile(row, emptyCol, emptyRow, emptyCol, length);
                }
            }
        }
    }
}