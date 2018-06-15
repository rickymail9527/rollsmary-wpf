using RollsMary.Base.View;

namespace RollsMary.EMI.View.Popup {
    /// <summary>
    /// Description for RemittanceExchangeView.
    /// </summary>
    public partial class UsrPreviewDepositWithdrawView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the BPlayExchangeView class.
        /// </summary>
        public UsrPreviewDepositWithdrawView() {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrPreviewDepositWithdrawView(null);
            InitializeComponent();
        }
        public UsrPreviewDepositWithdrawView(string pKey = null) {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrPreviewDepositWithdrawView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrPreviewDepositWithdrawView(null);
        }
    }
}