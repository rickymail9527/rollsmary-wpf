using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentJunketDtl.xaml
    /// </summary>
    public partial class AgentJunketDtlView : BaseCore {
        public AgentJunketDtlView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentJunketDtl(null);
            InitializeComponent();
        }

        public AgentJunketDtlView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentJunketDtl(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentJunketDtl(null);
        }
    }
}
