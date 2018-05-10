using RollsMary.Base.View;

namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for AgentExpCreditLstView.xaml
    /// </summary>
    public partial class AgentExpCreditLstView : BaseCore {
        public AgentExpCreditLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentExpCreditLst(null);
            InitializeComponent();
        }

        public AgentExpCreditLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentExpCreditLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentExpCreditLst(null);
        }

    }
}
