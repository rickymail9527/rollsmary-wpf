using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranBLst_DICJView.
    /// </summary>
    public partial class ChipTranBLst_DICJView : BaseCore {

        public ChipTranBLst_DICJView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranLst_DICJ(null);
            InitializeComponent();
        }

        public ChipTranBLst_DICJView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranLst_DICJ(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranLst_DICJ(null);
        }
    }
}