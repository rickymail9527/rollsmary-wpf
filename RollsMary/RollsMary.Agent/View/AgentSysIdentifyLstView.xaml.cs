using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentSysIdentifyLstView.xaml
    /// </summary>
    public partial class AgentSysIdentifyLstView : BaseCore {

        public AgentSysIdentifyLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSysIdentifyLst(null);
            InitializeComponent();
        }

        public AgentSysIdentifyLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSysIdentifyLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSysIdentifyLst(null);
        }
    }
}
