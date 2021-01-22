using RollsMary.Base.View;

namespace RollsMary.Store.View {

    /// <summary>
    /// Description for PopupActionBy.
    /// </summary>
    public partial class CapitalTranBDtlView : BaseCore {

        public CapitalTranBDtlView() {
            this.DataContext = Store.ViewModel.ViewModelLocator.CapitalTranDtl(null);
            InitializeComponent();
        }

        public CapitalTranBDtlView(string pKey = null) {
            this.DataContext = Store.ViewModel.ViewModelLocator.CapitalTranDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CapitalTranDtl(null);
        }
    }
}