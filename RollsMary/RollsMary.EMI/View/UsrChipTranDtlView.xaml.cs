using RollsMary.Base.View;

namespace RollsMary.EMI.View {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class UsrChipTranDtlView : BaseCore {

        public UsrChipTranDtlView() {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrChipTranDtlView(null);
            InitializeComponent();
        }

        public UsrChipTranDtlView(string pKey = null) {
            this.DataContext = EMI.ViewModel.ViewModelLocator.UsrChipTranDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.UsrChipTranDtlView(null);
        }
    }
}