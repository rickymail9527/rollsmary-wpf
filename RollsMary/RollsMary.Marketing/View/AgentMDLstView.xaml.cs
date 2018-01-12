using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for AgentMDLstView.xaml
    /// </summary>
    public partial class AgentMDLstView : BaseCore {
        public AgentMDLstView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.AgentMDLstView(null);
            InitializeComponent();
        }

        public AgentMDLstView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.AgentMDLstView(pKey);
            InitializeComponent();
        }
        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.AgentMDLstView(null);
        }
    }
}
