using RollsMary.Base.View;

namespace RollsMary.EMI.View {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class UsrDepositWithdrawRequestDtlView : BaseCore {

        public UsrDepositWithdrawRequestDtlView() {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrDepositWithdrawRequestDtlView(null);
            InitializeComponent();
        }

        public UsrDepositWithdrawRequestDtlView(string pKey = null) {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrDepositWithdrawRequestDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrDepositWithdrawRequestDtlView(null);
        }
    }
}