using System.Windows;

namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for NotifyMessageBoxView.xaml
    /// </summary>
    public partial class NotifyMessageBoxView : Window {
        public NotifyMessageBoxView(ViewModel.Popup.NotifyMessageBoxViewModel viewMode) {
            InitializeComponent();
            this.DataContext = viewMode;
        }
    }
}
