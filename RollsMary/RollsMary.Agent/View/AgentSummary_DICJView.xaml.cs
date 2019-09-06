using RollsMary.Base.View;

namespace RollsMary.Agent.View {

    /// <summary>
    /// Description for AgentSummary_DICJView.
    /// </summary>
    public partial class AgentSummary_DICJView : BaseCore {

        public AgentSummary_DICJView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSummary_DICJ(null);
            InitializeComponent();
        }

        public AgentSummary_DICJView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSummary_DICJ(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentSummary_DICJ(null);
        }
    }
}