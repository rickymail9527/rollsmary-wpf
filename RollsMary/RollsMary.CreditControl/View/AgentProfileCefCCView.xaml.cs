using RollsMary.Base.View;

namespace RollsMary.CreditControl.View {
    /// <summary>
    /// Description for CCAgentStoreView.
    /// </summary>
    public partial class AgentProfileCefCCView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the AgentProfileCefCCView class.
        /// </summary>
        public AgentProfileCefCCView() {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.AgentProfileCefCC(null);
            InitializeComponent();
        }

        public AgentProfileCefCCView(string pKey = null) {
            this.DataContext = CreditControl.ViewModel.ViewModelLocator.AgentProfileCefCC(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentProfileCefCC(null);
        }

    }
}