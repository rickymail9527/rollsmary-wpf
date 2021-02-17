using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentSummaryMainView.xaml
    /// </summary>
    public partial class AgentSummaryMainView : BaseCore {
        public AgentSummaryMainView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSummaryMain(null);
            InitializeComponent();
        }

        public AgentSummaryMainView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSummaryMain(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSummaryMain(null);
        }
    }
}
