using RollsMary.Base.View;

namespace RollsMary.Agent.View {

    public partial class AgentSMSMessageWithTelView : BaseCore {
        public AgentSMSMessageWithTelView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSMSMessageWithTel(null);
            InitializeComponent();
        }

        public AgentSMSMessageWithTelView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentSMSMessageWithTel(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentSMSMessageWithTel(null);
        }
    }
}
