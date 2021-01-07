using RollsMary.Base.View;

namespace RollsMary.Agent.View {

    public partial class AgentSMSMessageView : BaseCore {
        public AgentSMSMessageView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSMSMessage(null);
            InitializeComponent();
        }

        public AgentSMSMessageView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSMSMessage(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentSMSMessage(null);
        }
    }
}
