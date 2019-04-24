using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranLst_DICJView.
    /// </summary>
    public partial class ChipTranILst_DICJView : BaseCore {

        public ChipTranILst_DICJView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranLst_DICJ(null);
            InitializeComponent();
        }

        public ChipTranILst_DICJView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranLst_DICJ(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranLst_DICJ(null);
        }
    }
}