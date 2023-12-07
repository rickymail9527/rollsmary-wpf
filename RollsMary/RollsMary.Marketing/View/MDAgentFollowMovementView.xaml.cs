using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDAgentFollowMovementView.xaml
    /// </summary>
    public partial class MDAgentFollowMovementView : BaseCore {
        public MDAgentFollowMovementView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentFollowMovementView(null);
            InitializeComponent();
        }

        public MDAgentFollowMovementView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentFollowMovementView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDAgentFollowMovementView(null);
        }
    }
}
