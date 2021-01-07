using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class AgentFollowView : BaseCore {
        public AgentFollowView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentFollow(null);
            InitializeComponent();
        }

        public AgentFollowView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentFollow(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentFollow(null);
        }
    }
}
