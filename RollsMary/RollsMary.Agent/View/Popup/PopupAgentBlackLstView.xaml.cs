using System.Windows;
using System.Windows.Input;

namespace RollsMary.Agent.View.Popup {
    /// <summary>
    /// Interaction logic for PopupAgentBlackLstView.xaml
    /// </summary>
    public partial class PopupAgentBlackLstView : Window {
        public PopupAgentBlackLstView(ViewModel.Popup.PopupAgentBlackLstViewModel viewMode) {
            InitializeComponent();
            this.DataContext = viewMode;
        }

        private void TitleBar_MouseLeftButtonDown(object sender, MouseButtonEventArgs e) {
            this.DragMove();
        }
    }
}
