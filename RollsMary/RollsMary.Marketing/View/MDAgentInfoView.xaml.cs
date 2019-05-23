
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDAgentFollowMovementView.xaml
    /// </summary>
    public partial class MDAgentInfoView : BaseCore {
        public MDAgentInfoView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentInfoView(null);
            InitializeComponent();
        }

        public MDAgentInfoView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentInfoView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentInfoView(null);
        }
    }
}
