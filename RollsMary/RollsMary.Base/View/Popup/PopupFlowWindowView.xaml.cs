using System.Windows;

namespace RollsMary.Base.View.Popup {

    /// <summary>
    /// Description for PopupBaseWindow.
    /// </summary>
    ///
    public partial class PopupFlowWindowView : Window {

        /// <summary>
        /// Initializes a new instance of the PopupBaseWindow class.
        /// </summary>
        public PopupFlowWindowView() {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupFlowWindow(null);
            InitializeComponent();
        }

        public PopupFlowWindowView(string pKey = null) {
            this.DataContext = Base.ViewModel.ViewModelLocator.PopupFlowWindow(pKey);                      
            InitializeComponent();
        }
    }
}