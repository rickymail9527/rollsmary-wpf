using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentManager.xaml
    /// </summary>
    public partial class AgentManagerView : BaseCore {
        public AgentManagerView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentManager(null);
            InitializeComponent();
        }

        public AgentManagerView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentManager(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentManager(null);
        }
    }
}
