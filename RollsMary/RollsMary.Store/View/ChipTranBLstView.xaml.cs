using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranBLstView.
    /// </summary>
    public partial class ChipTranBLstView : BaseCore {

        public ChipTranBLstView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranLst(null);
            InitializeComponent();
        }

        public ChipTranBLstView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranLst(null);
        }
    }
}