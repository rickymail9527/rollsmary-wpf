using RollsMary.Base.View;

namespace RollsMary.Agent.View {

    /// <summary>
    /// Description for AgentSummaryView.
    /// </summary>
    public partial class AgentSummaryView : BaseCore {

        public AgentSummaryView() {
            //this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSummary(null);
            InitializeComponent();
        }

        public AgentSummaryView(string pKey = null) {
            //this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSummary(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentSummary(null);
        }
    }
}