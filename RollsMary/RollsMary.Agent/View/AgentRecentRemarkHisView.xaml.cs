using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    public partial class AgentRecentRemarkHisView : BaseCore {
        public AgentRecentRemarkHisView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRecentRemarkHis(null);
            InitializeComponent();
        }

        public AgentRecentRemarkHisView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentRecentRemarkHis(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentRecentRemarkHis(null);
        }
    }
}
