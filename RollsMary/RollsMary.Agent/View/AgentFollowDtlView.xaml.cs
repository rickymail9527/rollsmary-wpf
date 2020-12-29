using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class AgentFollowDtlView : BaseCore {
        public AgentFollowDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentFollowDtl(null);
            InitializeComponent();
        }

        public AgentFollowDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentFollowDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentFollowDtl(null);
        }
    }
}
