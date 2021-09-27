using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentProfileView.xaml
    /// </summary>
    public partial class AgentProfileView : BaseCore {

        public AgentProfileView() {
            this.DataContext = ViewModel.ViewModelLocator.AgentProfile(null);
            InitializeComponent();
        }

        public AgentProfileView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.AgentProfile(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentProfile(null);
        }
    }
}
