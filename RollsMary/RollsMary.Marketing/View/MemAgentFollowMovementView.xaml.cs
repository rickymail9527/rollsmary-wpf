
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDAgentFollowMovementView.xaml
    /// </summary>
    public partial class MemAgentFollowMovementView : BaseCore {
        public MemAgentFollowMovementView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemAgentFollowMovementView(null);
            InitializeComponent();
        }

        public MemAgentFollowMovementView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemAgentFollowMovementView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MemAgentFollowMovementView(null);
        }
    }
}

