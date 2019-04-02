using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CreditControlAssessView.
    /// </summary>
    public partial class CreditControlTmpCreditView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlAssessView class.
        /// </summary>
        public CreditControlTmpCreditView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlTmpCredit(null);
            InitializeComponent();
        }

        public CreditControlTmpCreditView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlTmpCredit(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditControlTmpCredit(null);
        }
    }
}