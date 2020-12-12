
using RollsMary.Base.View;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for MDAgentTypeApproveView.xaml
    /// </summary>
    public partial class AgentApplicationTokenView : BaseCore {
        public AgentApplicationTokenView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.AgentApplicationToken(null);
            InitializeComponent();
        }

        public AgentApplicationTokenView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.AgentApplicationToken(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Rolling.ViewModel.ViewModelLocator.AgentApplicationToken(null);
        }
    }
}