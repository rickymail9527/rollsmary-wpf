using RollsMary.Base.View;

namespace RollsMary.EMI.View {
    /// <summary>
    /// Description for ChipTranBLstView.
    /// </summary>
    public partial class UsrDepositWithdrawRequestLstView : BaseCore {

        public UsrDepositWithdrawRequestLstView() {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrDepositWithdrawRequestLstView(null);
            InitializeComponent();
        }

        public UsrDepositWithdrawRequestLstView(string pKey = null) {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrDepositWithdrawRequestLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrDepositWithdrawRequestLstView(null);
        }
    }
}