using System.Windows;

namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupBaseWindow.
    /// </summary>
    ///
    public partial class PopupBaseWindowView : Window {

        /// <summary>
        /// Initializes a new instance of the PopupBaseWindow class.
        /// </summary>
        public PopupBaseWindowView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupBaseWindow(null);
            InitializeComponent();
        }

        public PopupBaseWindowView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupBaseWindow(pKey);                      
            InitializeComponent();
        }
    }
}