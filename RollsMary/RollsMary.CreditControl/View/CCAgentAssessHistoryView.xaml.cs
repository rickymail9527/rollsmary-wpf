using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentAssessHistoryView.
    /// </summary>
    public partial class CCAgentAssessHistoryView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CCAgentAssessHistoryView class.
        /// </summary>
        public CCAgentAssessHistoryView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentAssessHistory(null);
            InitializeComponent();
        }

        public CCAgentAssessHistoryView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentAssessHistory(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentAssessHistory(null);
        }
    }
}