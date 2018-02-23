using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for CRMDashboardView.xaml
    /// </summary>
    public partial class CRMDashboardView : BaseCore {
        public CRMDashboardView() {
            //this.DataContext = Agent.ViewModel.ViewModelLocator.AgentDashboard(null);
            InitializeComponent();
        }

        public CRMDashboardView(string pKey = null) {
            //this.DataContext = Agent.ViewModel.ViewModelLocator.AgentDashboard(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentDashboard(null);
        }
    }
}
