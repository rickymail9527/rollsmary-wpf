
using RollsMary.Base.View;

namespace RollsMary.Marketing.View {
    /// <summary>
    /// Interaction logic for MDAgentFollowMovementDtlView.xaml
    /// </summary>
    public partial class MDVIPAgentFollowActionDtlView : BaseCore {
        public MDVIPAgentFollowActionDtlView() {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDVIPAgentFollowActionDtlView(null);
            InitializeComponent();
        }

        public MDVIPAgentFollowActionDtlView(string pKey = null) {
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDVIPAgentFollowActionDtlView(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = Marketing.ViewModel.ViewModelLocator.MDVIPAgentFollowActionDtlView(null);
        }
    }
}

