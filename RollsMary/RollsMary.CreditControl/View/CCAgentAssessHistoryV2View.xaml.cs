using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentAssessHistoryView.
    /// </summary>
    public partial class CCAgentAssessHistoryV2View : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CCAgentAssessHistoryView class.
        /// </summary>
        public CCAgentAssessHistoryV2View() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentAssessHistoryV2(null);
            InitializeComponent();
        }

        public CCAgentAssessHistoryV2View(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentAssessHistoryV2(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentAssessHistoryV2(null);
        }
    }
}