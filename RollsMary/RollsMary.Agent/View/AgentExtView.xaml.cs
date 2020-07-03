using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentExtView.xaml
    /// </summary>
    public partial class AgentExtView : BaseCore {
        public AgentExtView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentExt(null);
            InitializeComponent();
        }

        public AgentExtView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentExt(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentExt(null);
        }
    }
}
