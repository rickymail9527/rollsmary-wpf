using RollsMary.Base.View;

namespace RollsMary.Others.View.Popup {
    /// <summary>
    /// Description for RemittanceExchangeCancelView.
    /// </summary>
    public partial class RemittanceExchangeCancelView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the BPlayExchangeView class.
        /// </summary>
        public RemittanceExchangeCancelView() {
            this.DataContext = Others.ViewModel.ViewModelLocator.RemittanceExchangeCancel(null);
            InitializeComponent();
        }
        public RemittanceExchangeCancelView(string pKey = null) {
            this.DataContext = Others.ViewModel.ViewModelLocator.RemittanceExchangeCancel(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.RemittanceExchangeCancel(null);
        }
    }
}