using RollsMary.Base.View;

namespace RollsMary.BPlay.View.Popup {
    /// <summary>
    /// Description for BPlayExchangeView.
    /// </summary>
    public partial class BPlayExchangeView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the BPlayExchangeView class.
        /// </summary>
        public BPlayExchangeView() {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlayExchange(null);
            InitializeComponent();
        }
        public BPlayExchangeView(string pKey = null) {
            this.DataContext = BPlay.ViewModel.ViewModelLocator.BPlayExchange(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.BPlayExchange(null);
        }
    }
}