using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranLstView.
    /// </summary>
    public partial class CapitalTranBLstView : BaseCore {

        public CapitalTranBLstView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.CapitalTranBLst(null);
            InitializeComponent();
        }

        public CapitalTranBLstView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.CapitalTranBLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CapitalTranBLst(null);
        }

    }
}