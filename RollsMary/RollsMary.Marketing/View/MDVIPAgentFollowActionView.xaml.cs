
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDAgentFollowMovementView.xaml
    /// </summary>
    public partial class MDVIPAgentFollowActionView : BaseCore {
        public MDVIPAgentFollowActionView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDVIPAgentFollowActionView(null);
            InitializeComponent();
        }

        public MDVIPAgentFollowActionView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDVIPAgentFollowActionView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDVIPAgentFollowActionView(null);
        }
    }
}

