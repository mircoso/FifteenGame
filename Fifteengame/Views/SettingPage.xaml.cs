using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using Xamarin.Forms;

namespace Fifteengame.Views
{
    public partial class SettingPage : ContentPage
    {
        public ObservableCollection<string> Categories { get; set; }

        public int SelectedCategory { get; set; }

        public SettingPage()
        {
            InitializeComponent();
            this.Categories = new ObservableCollection<string>() { "Easy", "Medim", "Hard" };

            int setting = 1;

            if (Application.Current.Properties.ContainsKey("level") &&
                !string.IsNullOrEmpty(Application.Current.Properties["level"]?.ToString()))
            {
                setting = int.Parse(Application.Current.Properties["level"]?.ToString());
            }
            this.SelectedCategory = setting;

            this.BindingContext = this;


        }

        void OnSelectionChanged(object sender, Telerik.XamarinForms.Common.ValueChangedEventArgs<int> e)
        {
            Application.Current.Properties["level"] = e.NewValue.ToString();
        }

    }
}
