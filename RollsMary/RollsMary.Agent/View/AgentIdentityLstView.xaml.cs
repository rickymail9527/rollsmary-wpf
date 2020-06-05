using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Description for CreditControlLst.
    /// </summary>
    public partial class AgentIdentityLstView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlLst class.
        /// </summary>
        public AgentIdentityLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentIdentityLst(null);
            InitializeComponent();
        }

        public AgentIdentityLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentIdentityLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentIdentityLst(null);
        }
    }
}