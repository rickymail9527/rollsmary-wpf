using RollsMary.Share.Global;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupBaseWindow.
    /// </summary>
    ///
    public partial class PopupBaseWindowView_Manual : Window {

        /// <summary>
        /// Initializes a new instance of the PopupBaseWindow class.
        /// </summary>
        public PopupBaseWindowView_Manual() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupBaseWindow(null);
            InitializeComponent();
        }

        public PopupBaseWindowView_Manual(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupBaseWindow(pKey);
            InitializeComponent();
        }

        private void Window_StateChanged(object sender, System.EventArgs e) {
            SetLocation();
        }
        private void Window_Loaded(object sender, RoutedEventArgs e) {
            SetLocation();
        }
        private void SetLocation() {
            //所有popup 跟 main，並且不影響到FullScreen
            int _LeftMerge = 50;
            int _topMerge = 25;
            this.Left = SysInfo.RollsMaryLocationLeft + _LeftMerge;
            this.Top = SysInfo.RollsMaryLocationTop + _topMerge;
        }
     
    }
}