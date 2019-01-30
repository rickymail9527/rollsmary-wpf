
using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for MDAgentFollowMovementView.xaml
    /// </summary>
    public partial class AgentSysIdentifyDtlView : BaseCore {
        public AgentSysIdentifyDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSysIdentifyDtl(null);
            InitializeComponent();
        }

        public AgentSysIdentifyDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSysIdentifyDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSysIdentifyDtl(null);
        }
    }
}

