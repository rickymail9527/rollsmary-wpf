using RollsMary.Base.View;

namespace RollsMary.Foreign.View {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class ForeignTranDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>

        public ForeignTranDtlView() {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTranDtl(null);
            InitializeComponent();
        }

        public ForeignTranDtlView(string pKey = null) {
            this.DataContext = Foreign.ViewModel.ViewModelLocator.ForeignTranDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.ForeignTranDtl(null);
        }

    }
}