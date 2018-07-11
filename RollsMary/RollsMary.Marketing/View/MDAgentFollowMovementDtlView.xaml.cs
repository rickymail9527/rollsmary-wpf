using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDAgentFollowMovementDtlView.xaml
    /// </summary>
    public partial class MDAgentFollowMovementDtlView : BaseCore {
        public MDAgentFollowMovementDtlView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentFollowMovementDtlView(null);
            InitializeComponent();
        }

        public MDAgentFollowMovementDtlView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentFollowMovementDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentFollowMovementDtlView(null);
        }
    }
}
