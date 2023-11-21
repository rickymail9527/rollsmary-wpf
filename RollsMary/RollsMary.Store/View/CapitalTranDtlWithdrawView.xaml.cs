using RollsMary.Base.View;

namespace RollsMary.Store.View {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class CapitalTranDtlWithdrawView : BaseCore {

        public CapitalTranDtlWithdrawView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.CapitalTranDtl(null);
            InitializeComponent();
        }

        public CapitalTranDtlWithdrawView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.CapitalTranDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CapitalTranDtl(null);
        }
    }
}