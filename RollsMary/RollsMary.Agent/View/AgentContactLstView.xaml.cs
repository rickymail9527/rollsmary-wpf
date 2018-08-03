using RollsMary.Base.View;


namespace RollsMary.Agent.View {
    /// <summary>
    /// Interaction logic for DevicesLstView.xaml
    /// </summary>
    public partial class AgentContactLstView : BaseCore {
        public AgentContactLstView() {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentContactLst(null);
            InitializeComponent();
        }

        public AgentContactLstView(string pKey = null) {
            this.DataContext = Agent.ViewModel.ViewModelLocator.AgentContactLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentContactLst(null);
        }
    }
}
