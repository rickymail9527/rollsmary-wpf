using RollsMary.Base.View;

namespace RollsMary.EMI.View {
    /// <summary>
    /// Description for ChipTranBLstView.
    /// </summary>
    public partial class UsrChipTranLstView : BaseCore {

        public UsrChipTranLstView() {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrChipTranLstView(null);
            InitializeComponent();
        }

        public UsrChipTranLstView(string pKey = null) {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrChipTranLstView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrChipTranLstView(null);
        }
    }
}