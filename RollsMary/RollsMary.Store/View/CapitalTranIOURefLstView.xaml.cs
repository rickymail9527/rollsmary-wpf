using RollsMary.Base.View;

namespace RollsMary.Store.View {
    /// <summary>
    /// Description for ChipTranLstView.
    /// </summary>
    public partial class CapitalTranIOURefLstView : BaseCore {

        public CapitalTranIOURefLstView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.CapitalTranIOURefLst(null);
            InitializeComponent();
        }

        public CapitalTranIOURefLstView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.CapitalTranIOURefLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CapitalTranIOURefLst(null);
        }
    }
}