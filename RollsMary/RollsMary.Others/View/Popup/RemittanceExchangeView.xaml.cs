using RollsMary.Base.View;

namespace RollsMary.Others.View.Popup {
    /// <summary>
    /// Description for RemittanceExchangeView.
    /// </summary>
    public partial class RemittanceExchangeView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the BPlayExchangeView class.
        /// </summary>
        public RemittanceExchangeView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.RemittanceExchange(null);
            InitializeComponent();
        }
        public RemittanceExchangeView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.RemittanceExchange(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RemittanceExchange(null);
        }
    }
}