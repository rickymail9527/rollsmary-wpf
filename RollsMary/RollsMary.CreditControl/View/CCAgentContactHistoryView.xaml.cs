using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentContactHistoryView.
    /// </summary>
    public partial class CCAgentContactHistoryView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CCAgentContactHistoryView class.
        /// </summary>
        public CCAgentContactHistoryView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentContactHistory(null);
            InitializeComponent();
        }

        public CCAgentContactHistoryView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentContactHistory(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentContactHistory(null);
        }
    }
}