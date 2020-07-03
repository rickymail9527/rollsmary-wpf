using RollsMary.Base.View;

namespace RollsMary.EMI.View {
    /// <summary>
    /// Description for ChipTranBLstView.
    /// </summary>
    public partial class UsrChipCapitalBalView : BaseCore {

        public UsrChipCapitalBalView() {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrChipCapitalBalView(null);
            InitializeComponent();
        }

        public UsrChipCapitalBalView(string pKey = null) {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrChipCapitalBalView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrChipCapitalBalView(null);
        }
    }
}