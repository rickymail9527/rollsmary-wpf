using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentAccountLockLstView.xaml
    /// </summary>
    public partial class AgentAccountLockLstView : BaseCore {
        public AgentAccountLockLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentAccountLockLst(null);

            InitializeComponent();
        }

        public AgentAccountLockLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentContactLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentContactLst(null);
        }
    }
}
