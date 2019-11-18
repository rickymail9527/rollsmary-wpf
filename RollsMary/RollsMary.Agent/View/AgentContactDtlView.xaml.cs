using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// 
    /// </summary>
    public partial class AgentContactDtlView : BaseCore {

        /// <summary>
        /// Initializes a new instance of the CreditControlContactView class.
        /// </summary>
        public AgentContactDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentContactDtl(null);
            InitializeComponent();
        }

        public AgentContactDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentContactDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentContactDtl(null);
        }
    }
}