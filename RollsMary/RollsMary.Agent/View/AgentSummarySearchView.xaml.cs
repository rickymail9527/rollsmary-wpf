using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Description for AgentSummarySearchControlView.
    /// </summary>
    public partial class AgentSummarySearchView : BaseCore {
        /// <summary>
        /// Initializes a new instance of the AgentSummarySearchControlView class.
        /// </summary>
        public AgentSummarySearchView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSummarySearch(null);
            InitializeComponent();
        }

        public AgentSummarySearchView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSummarySearch(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentSummarySearch(null);
        }
    }
}