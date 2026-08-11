using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.View.Popup {
    /// <summary>
    /// Interaction logic for PopupBaseCustomWindow.xaml
    /// </summary>
    public partial class PopupBaseCustomWindow : Window {

        private bool _isMouseDown = false;

        public PopupBaseCustomWindow() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupBaseWindow(null);
            InitializeComponent();
        }

        public PopupBaseCustomWindow(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupBaseWindow(pKey);
            InitializeComponent();
        }

        private void TitleBar_MouseLeftButtonDown(object sender, MouseButtonEventArgs e) {
            _isMouseDown = true;
            this.DragMove();
        }

        private void TitleBar_MouseLeftButtonUp(object sender, MouseButtonEventArgs e) {
            _isMouseDown = false;
        }

        private void TitleBar_MouseMove(object sender, MouseEventArgs e) {
            // if we are dragging and Maximized, retore window
            if (_isMouseDown && this.WindowState == System.Windows.WindowState.Maximized) {
                _isMouseDown = false;
                this.WindowState = System.Windows.WindowState.Normal;
            }
        }
    }
}
