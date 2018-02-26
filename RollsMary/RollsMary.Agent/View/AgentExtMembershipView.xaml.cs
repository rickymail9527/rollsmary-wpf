using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentExtView.xaml
    /// </summary>
    public partial class AgentExtMembershipView : BaseCore {
        public AgentExtMembershipView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentExtMembership(null);
            InitializeComponent();
        }

        public AgentExtMembershipView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentExtMembership(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentExtMembership(null);
        }
    }
}
