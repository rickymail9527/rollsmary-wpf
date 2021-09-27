using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class CreditControlLstV3View : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>
        public CreditControlLstV3View() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlLstV3(null);
            InitializeComponent();
        }

        public CreditControlLstV3View(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlLstV3(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditControlLstV3(null);
        }
    }
}