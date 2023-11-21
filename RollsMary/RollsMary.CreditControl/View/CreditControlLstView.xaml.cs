using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class CreditControlLstView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>
        public CreditControlLstView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlLst(null);
            InitializeComponent();
        }

        public CreditControlLstView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditControlLst(null);
        }
    }
}