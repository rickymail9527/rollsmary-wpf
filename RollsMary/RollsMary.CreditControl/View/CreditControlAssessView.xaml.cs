using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CreditControlAssessView.
    /// </summary>
    public partial class CreditControlAssessView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlAssessView class.
        /// </summary>
        public CreditControlAssessView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAssess(null);
            InitializeComponent();
        }

        public CreditControlAssessView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAssess(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAssess(null);
        }
    }
}