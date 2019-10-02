using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranLstView.
    /// </summary>
    public partial class CapitalTranHLstView : BaseCore {

        public CapitalTranHLstView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.CapitalTranLst(null);
            InitializeComponent();
        }

        public CapitalTranHLstView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.CapitalTranLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CapitalTranLst(null);
        }
    }
}