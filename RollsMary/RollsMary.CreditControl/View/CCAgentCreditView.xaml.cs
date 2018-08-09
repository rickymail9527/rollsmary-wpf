using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentCreditView.
    /// </summary>
    public partial class CCAgentCreditView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CCAgentCreditView class.
        /// </summary>
        public CCAgentCreditView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentCredit(null);
            InitializeComponent();
        }

        public CCAgentCreditView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.CCAgentCredit(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.CCAgentCredit(null);
        }
    }
}