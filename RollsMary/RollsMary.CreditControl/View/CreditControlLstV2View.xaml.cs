using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class CreditControlLstV2View : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>
        public CreditControlLstV2View() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlLstV2(null);
            InitializeComponent();
        }

        public CreditControlLstV2View(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlLstV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditControlLstV2(null);
        }
    }
}