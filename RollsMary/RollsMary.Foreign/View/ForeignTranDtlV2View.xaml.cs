using RollsMary.Base.View;

namespace RollsMary.Foreign.View {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class ForeignTranDtlV2View : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>

        public ForeignTranDtlV2View() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTranDtlV2(null);
            InitializeComponent();
        }

        public ForeignTranDtlV2View(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTranDtlV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignTranDtlV2(null);
        }
    }
}