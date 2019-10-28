using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranLstView.
    /// </summary>
    public partial class ChipTranILstView : BaseCore {

        public ChipTranILstView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranLst(null);
            InitializeComponent();
        }

        public ChipTranILstView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.ChipTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ChipTranLst(null);
        }
    }
}