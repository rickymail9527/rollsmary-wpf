
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDAgentFollowMovementDtlView.xaml
    /// </summary>
    public partial class MemAgentFollowMovementDtlView : BaseCore {
        public MemAgentFollowMovementDtlView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemAgentFollowMovementDtlView(null);
            InitializeComponent();
        }

        public MemAgentFollowMovementDtlView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemAgentFollowMovementDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemAgentFollowMovementDtlView(null);
        }
    }
}

