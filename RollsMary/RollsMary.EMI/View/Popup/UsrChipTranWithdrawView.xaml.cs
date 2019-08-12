using RollsMary.Base.View;

namespace RollsMary.EMI.View.Popup {
    /// <summary>
    /// Interaction logic for ChipTranWithdraw.xaml
    /// </summary>
    public partial class UsrChipTranWithdrawView : BaseCore {
        public UsrChipTranWithdrawView() {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrChipTranWithdrawView(null);
            InitializeComponent();
        }

        public UsrChipTranWithdrawView(string pKey = null) {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrChipTranWithdrawView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrChipTranWithdrawView(null);
        }
    }
}
