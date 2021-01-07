using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CreditControlAssessView.
    /// </summary>
    public partial class CreditControlPenaltyProblemView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlAssessView class.
        /// </summary>
        public CreditControlPenaltyProblemView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlPenaltyProblem(null);
            InitializeComponent();
        }

        public CreditControlPenaltyProblemView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CreditControlPenaltyProblem(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CreditControlPenaltyProblem(null);
        }
    }
}