using System;
using System.Collections.Generic;
using Xamarin.Forms;

namespace Fifteengame
{
    public class Tile
    {
        public Tile(int row, int col)
        {
            Row = row;
            Col = col;

            int c = (row * 4) + (col + 1);

            TileView = new ContentView
            {
                Padding = new Thickness(1),

                // Get the bitmap for each tile 
                Content = new Image
                {
                    Source = ImageSource.FromResource(string.Format("Fifteengame.Resources.Tema1.{0}.png", c)),
                    VerticalOptions = LayoutOptions.CenterAndExpand,
                    HorizontalOptions = LayoutOptions.CenterAndExpand
                }
            };

            // Add TileView to dictionary for obtaining Tile from TileView
            Dictionary.Add(TileView, this);
        }

        public static Dictionary<View, Tile> Dictionary { get; } = new Dictionary<View, Tile>();

        public int Row { set; get; }

        public int Col { set; get; }

        public View TileView { private set; get; }
    }
}
